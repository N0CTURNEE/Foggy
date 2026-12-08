import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../errors/app_exceptions.dart';
import 'crypto_params.dart';
import 'saltyx_header.dart';

                                          
   
           
                                                                
                                                               
                                                                             
                                                                             
                                                                      
                                                               
                                                                           
                                                                              
                                                                        
                                                                            
                                                                     
class CryptoEngine {
  CryptoEngine._();

  static final AesGcm _aes = AesGcm.with256bits();

  static Uint8List randomBytes(int n) {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
  }

                                

  static final RegExp _invisible =
      RegExp('[\u00AD\u200B-\u200F\u202A-\u202E\u2060\uFEFF]');

                                                                        
                                                                    
                                                         
                                            
                                                        
                                                                             
  static String normalizePassword(String s) {
    final b = StringBuffer();
    for (final r in s.replaceAll(_invisible, '').runes) {
      if (r == 0x064A || r == 0x0649) {
        b.writeCharCode(0x06CC);
      } else if (r == 0x0643) {
        b.writeCharCode(0x06A9);
      } else if (r >= 0x0660 && r <= 0x0669) {
        b.writeCharCode(0x30 + r - 0x0660);
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        b.writeCharCode(0x30 + r - 0x06F0);
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }

                                                                           
                                                                            
                                
  static List<String> passwordCandidates(String password) {
    final n = normalizePassword(password);
    return n == password ? [password] : [n, password];
  }

  static Future<Uint8List> deriveKey(
      String password, List<int> salt, int iterations) async {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: CryptoParams.keyBytes * 8,
    );
    final key = await kdf.deriveKey(
      secretKey: SecretKey(utf8Of(password)),
      nonce: salt,
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  static Uint8List chunkNonce(Uint8List base, int index) {
    final n = Uint8List(CryptoParams.chunkNonceBytes);
    n.setRange(0, base.length, base);
                                             
    for (var i = 0; i < 8; i++) {
      n[4 + i] = (index >> (8 * (7 - i))) & 0xFF;
    }
    return n;
  }

                                                                  
  static int chunkCount(int size, int chunkSize) =>
      size == 0 ? 1 : (size + chunkSize - 1) ~/ chunkSize;

                                                                
                                                               
     
                                                                         
                                                                     
  static Future<String> encryptFile({
    required String inputPath,
    required String outputPath,
    required String password,
    required SaltyxContentType contentType,
    required String originalName,
    required String mimeType,
    void Function(int processed, int total)? onProgress,
    FutureOr<bool> Function()? isCancelled,
    void Function()? onKeyReady,
  }) async {
    final input = File(inputPath);
    if (!await input.exists()) throw FileNotFoundException();
    final total = await input.length();

    final salt = randomBytes(CryptoParams.saltBytes);
    final baseNonce = randomBytes(CryptoParams.baseNonceBytes);
    final header = SaltyxHeader(
      version: CryptoParams.currentVersion,
      contentType: contentType,
      chunkSize: CryptoParams.chunkSize,
      salt: salt,
      baseNonce: baseNonce,
      kdfId: CryptoParams.kdfIdPbkdf2Sha256,
      iterations: CryptoParams.pbkdf2Iterations,
      algoId: CryptoParams.algoIdAes256Gcm,
      originalName: originalName,
      mimeType: mimeType,
      originalSize: total,
    );
    final headerBytes = header.toBytes();

    final keyBytes = await deriveKey(
        normalizePassword(password), salt, CryptoParams.pbkdf2Iterations);
    final key = SecretKeyData(keyBytes);
    if (await _cancelled(isCancelled)) {
      keyBytes.fillRange(0, keyBytes.length, 0);
      throw OperationCancelledException();
    }
    onKeyReady?.call();

    final tmp = File('$outputPath.tmp');
    final sink = tmp.openWrite();
    var processed = 0;
    var chunkIndex = 0;

    try {
      sink.add(headerBytes);
                                                                             
                                                                         
                                                                         
                                         
      final buf = Uint8List(CryptoParams.chunkSize);
      var filled = 0;
      await for (final event in input.openRead()) {
        if (await _cancelled(isCancelled)) {
          throw OperationCancelledException();
        }
        var off = 0;
        while (off < event.length) {
          final n = min(event.length - off, buf.length - filled);
          buf.setRange(filled, filled + n, event, off);
          filled += n;
          off += n;
          if (filled == buf.length) {
            await _sealChunk(sink, key, baseNonce, chunkIndex++, headerBytes, buf);
            processed += buf.length;
            onProgress?.call(processed, total);
            filled = 0;
          }
        }
      }
      final rest = Uint8List.sublistView(buf, 0, filled);
                                                                             
                                                        
      if (rest.isNotEmpty || chunkIndex == 0) {
        await _sealChunk(sink, key, baseNonce, chunkIndex++, headerBytes, rest);
        processed += rest.length;
        onProgress?.call(processed, total);
      }
      if (processed != total) {
                                                       
        throw UnexpectedException('the file changed during encryption');
      }
      await sink.flush();
      await sink.close();
      await tmp.rename(outputPath);
      return outputPath;
    } on OperationCancelledException {
      await sink.close().catchError((_) {});
      await _deleteQuietly(tmp);
      rethrow;
    } catch (e) {
      await sink.close().catchError((_) {});
      await _deleteQuietly(tmp);
      throw _mapError(e);
    } finally {
      keyBytes.fillRange(0, keyBytes.length, 0);                           
    }
  }

  static Future<void> _sealChunk(
    IOSink sink,
    SecretKeyData key,
    Uint8List baseNonce,
    int index,
    List<int> aad,
    List<int> plain,
  ) async {
    final secretBox = await _aes.encrypt(
      plain,
      secretKey: key,
      nonce: chunkNonce(baseNonce, index),
      aad: aad,
    );
                                                                         
                                                  
    sink.add(secretBox.cipherText);
    sink.add(secretBox.mac.bytes);
  }

                                                                        
                                                                            
                                                        
     
                                                                            
                                                             
  static Future<String> decryptFile({
    required String inputPath,
    required String outputDir,
    required String password,
    void Function(int processed, int total)? onProgress,
    FutureOr<bool> Function()? isCancelled,
    void Function()? onKeyReady,
  }) async {
    final input = File(inputPath);
    if (!await input.exists()) throw FileNotFoundException();
    final total = await input.length();
    if (total < 40) throw InvalidContainerException();

    final raf = await input.open();
    Uint8List? keyBytes;
    try {
                         
      final peek = await _readUpTo(raf, min(total, CryptoParams.maxHeaderBytes));
      late SaltyxHeader header;
      late int headerLen;
      try {
        (header, headerLen) = SaltyxHeader.fromBytes(peek);
      } on FormatException {
        throw InvalidContainerException();
      }
      if (header.version != CryptoParams.currentVersion) {
        throw UnsupportedVersionException(header.version);
      }
      if (header.algoId != CryptoParams.algoIdAes256Gcm ||
          header.kdfId != CryptoParams.kdfIdPbkdf2Sha256) {
        throw InvalidContainerException('Unsupported algorithm ids in container.');
      }
                                                                     
      if (header.chunkSize != CryptoParams.chunkSize ||
          header.iterations < CryptoParams.minPbkdf2Iterations ||
          header.iterations > CryptoParams.maxPbkdf2Iterations ||
          header.originalSize < 0) {
        throw InvalidContainerException();
      }
                                                                
      final chunks = chunkCount(header.originalSize, header.chunkSize);
      final expectedTotal =
          headerLen + header.originalSize + chunks * CryptoParams.tagBytes;
      if (total != expectedTotal) throw TamperedFileException();

                                                            
      final headerBytes = Uint8List.fromList(Uint8List.sublistView(peek, 0, headerLen));

                                                                             
      final fullChunk = header.chunkSize + CryptoParams.tagBytes;
      await raf.setPosition(headerLen);
      var cipherProcessed = headerLen;
      final firstLen = min(fullChunk, total - cipherProcessed);
      final first = await _readExactly(raf, firstLen);
      final firstPlain = await _openFirstChunk(
        header: header,
        headerBytes: headerBytes,
        chunk: first,
        password: password,
        setKey: (k) => keyBytes = k,
      );
      final key = SecretKeyData(keyBytes!);
      if (await _cancelled(isCancelled)) throw OperationCancelledException();
      onKeyReady?.call();

                         
      final outName = _safeFileName(header.originalName);
      final outPath = await _uniquePath(outputDir, outName);
                                                                               
                                                                      
                                             
      final out = File('$outPath.foggy.part');
      final sink = out.openWrite();
      var chunkIndex = 1;
      var plaintextWritten = firstPlain.length;
      cipherProcessed += firstLen;

      try {
        sink.add(firstPlain);
        onProgress?.call(cipherProcessed, total);
        while (cipherProcessed < total) {
          if (await _cancelled(isCancelled)) {
            throw OperationCancelledException();
          }
          final need = min(fullChunk, total - cipherProcessed);
          final chunk = await _readExactly(raf, need);
          final cipherText =
              Uint8List.sublistView(chunk, 0, need - CryptoParams.tagBytes);
          final mac = Mac(Uint8List.sublistView(chunk, need - CryptoParams.tagBytes));
          try {
            final plain = await _aes.decrypt(
              SecretBox(cipherText,
                  nonce: chunkNonce(header.baseNonce, chunkIndex), mac: mac),
              secretKey: key,
              aad: headerBytes,
            );
            sink.add(plain);
            plaintextWritten += plain.length;
          } on SecretBoxAuthenticationError {
                                                                           
                                          
            throw TamperedFileException();
          }
          chunkIndex++;
          cipherProcessed += need;
          onProgress?.call(cipherProcessed, total);
        }
        if (plaintextWritten != header.originalSize ||
            chunkIndex != chunks) {
          throw TamperedFileException();
        }
        await sink.flush();
        await sink.close();
        await out.rename(outPath);
        return outPath;
      } on OperationCancelledException {
        await sink.close().catchError((_) {});
        await _deleteQuietly(out);
        rethrow;
      } catch (e) {
        await sink.close().catchError((_) {});
        await _deleteQuietly(out);
        throw _mapError(e, fallback: TamperedFileException());
      }
    } finally {
      final k = keyBytes;
      if (k != null) k.fillRange(0, k.length, 0);
      await raf.close();
    }
  }

                                                                             
                                                                    
  static Future<Uint8List> _openFirstChunk({
    required SaltyxHeader header,
    required Uint8List headerBytes,
    required Uint8List chunk,
    required String password,
    required void Function(Uint8List key) setKey,
  }) async {
    final cipherText =
        Uint8List.sublistView(chunk, 0, chunk.length - CryptoParams.tagBytes);
    final mac = Mac(Uint8List.sublistView(chunk, chunk.length - CryptoParams.tagBytes));
    for (final candidate in passwordCandidates(password)) {
      final k = await deriveKey(candidate, header.salt, header.iterations);
      try {
        final plain = await _aes.decrypt(
          SecretBox(cipherText,
              nonce: chunkNonce(header.baseNonce, 0), mac: mac),
          secretKey: SecretKeyData(k),
          aad: headerBytes,
        );
        setKey(k);
        return Uint8List.fromList(plain);
      } on SecretBoxAuthenticationError {
        k.fillRange(0, k.length, 0);
      }
    }
    throw WrongPasswordException();
  }

                      

  static Future<bool> _cancelled(FutureOr<bool> Function()? f) async =>
      f != null && await f();

                                                                         
  static SaltyxException _mapError(Object e, {SaltyxException? fallback}) {
    if (e is SaltyxException) return e;
    if (e is FileSystemException) {
      final code = e.osError?.errorCode;
      if (code == 28             ) return StorageFullException();
      return UnexpectedException('could not read or write the file');
    }
    return fallback ?? UnexpectedException();
  }

                                                              
  static Future<Uint8List> _readUpTo(RandomAccessFile raf, int n) async {
    final out = Uint8List(n);
    var got = 0;
    while (got < n) {
      final r = await raf.readInto(out, got, n);
      if (r <= 0) break;
      got += r;
    }
    return Uint8List.sublistView(out, 0, got);
  }

                                                                       
  static Future<Uint8List> _readExactly(RandomAccessFile raf, int n) async {
    final out = Uint8List(n);
    var got = 0;
    while (got < n) {
      final r = await raf.readInto(out, got, n);
      if (r <= 0) throw TamperedFileException();
      got += r;
    }
    return out;
  }

  static String _safeFileName(String name) {
    final cleaned = name
        .replaceAll(RegExp(r'[/\\\x00]'), '_')
        .trim();
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return 'restored.bin';
    }
    return cleaned;
  }

  static Future<String> _uniquePath(String dir, String name) async {
    var p = '$dir/$name';
    var i = 1;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final ext = dot > 0 ? name.substring(dot) : '';
    while (await File(p).exists()) {
      p = '$dir/$base ($i)$ext';
      i++;
    }
    return p;
  }

  static Future<void> _deleteQuietly(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}

                                                                       
                                                       
List<int> utf8Of(String s) => utf8.encode(s);

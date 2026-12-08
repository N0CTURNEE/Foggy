@Timeout(Duration(minutes: 15))
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:foggy/core/crypto/crypto_engine.dart';
import 'package:foggy/core/crypto/crypto_params.dart';
import 'package:foggy/core/crypto/saltyx_header.dart';
import 'package:foggy/core/errors/app_exceptions.dart';

                                                                             
                                                                           

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('foggy_test');
  });
  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  const pw = 'correct horse battery';

  Future<File> makeFile(String name, int size, [int seed = 42]) async {
    final f = File('${tmp.path}/$name');
    final raf = await f.open(mode: FileMode.write);
    final buf = Uint8List(1 << 20);
    var written = 0;
    var s = seed;
    while (written < size) {
      final n = (1 << 20).clamp(0, size - written);
      for (var i = 0; i < n; i++) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF;
        buf[i] = s & 0xFF;
      }
      await raf.writeFrom(buf, 0, n);
      written += n;
    }
    await raf.close();
    return f;
  }

  Future<bool> filesEqual(String a, String b) async {
    final x = await File(a).readAsBytes();
    final y = await File(b).readAsBytes();
    if (x.length != y.length) return false;
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) return false;
    }
    return true;
  }

  Future<String> encrypt(File src,
      {String password = pw,
      String? name,
      SaltyxContentType type = SaltyxContentType.file,
      String mime = 'application/octet-stream'}) {
    return CryptoEngine.encryptFile(
      inputPath: src.path,
      outputPath: '${tmp.path}/${src.uri.pathSegments.last}.foggy',
      password: password,
      contentType: type,
      originalName: name ?? src.uri.pathSegments.last,
      mimeType: mime,
    );
  }

  Future<String> decrypt(String container, {String password = pw}) =>
      CryptoEngine.decryptFile(
          inputPath: container, outputDir: tmp.path, password: password);

  Future<String> roundtrip(File src, {SaltyxContentType? type}) async {
    final enc = await encrypt(src, type: type ?? SaltyxContentType.file);
    return decrypt(enc);
  }

                                                              
  Future<String> tamper(String container, Uint8List Function(Uint8List) mutate) async {
    final bytes = await File(container).readAsBytes();
    final out = File('${container}_bad');
    await out.writeAsBytes(mutate(Uint8List.fromList(bytes)));
    return out.path;
  }

                                                                       
  Future<List<String>> strayFiles(Set<String> known) async {
    final names = <String>[];
    await for (final e in tmp.list()) {
      final n = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (!known.contains(n)) names.add(n);
    }
    return names;
  }

  Future<int> headerLength(String container) async {
    final b = await File(container).readAsBytes();
    return SaltyxHeader.fromBytes(b).$2;
  }

  group('roundtrip integrity (byte-by-byte)', () {
    test('multi-chunk file (> 2 chunks)', () async {
      final src = await makeFile('big.bin', (1 << 20) * 9 + 777);
      final out = await roundtrip(src);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('small image-like file (< 1 chunk)', () async {
      final src = await makeFile('photo.jpg', 12345);
      final out = await roundtrip(src, type: SaltyxContentType.image);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('exactly one chunk', () async {
      final src = await makeFile('exact.bin', CryptoParams.chunkSize);
      final out = await roundtrip(src);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('one chunk plus one byte', () async {
      final src = await makeFile('plus1.bin', CryptoParams.chunkSize + 1);
      final out = await roundtrip(src);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('single byte file', () async {
      final src = await makeFile('one.bin', 1);
      final out = await roundtrip(src);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('video file restores original name from header', () async {
      final src = await makeFile('clip.mp4', 5000);
      final enc = await encrypt(src,
          type: SaltyxContentType.video, mime: 'video/mp4');
                                                                              
                                                                
      final outDir = await Directory('${tmp.path}/out').create();
      final out = await CryptoEngine.decryptFile(
          inputPath: enc, outputDir: outDir.path, password: pw);
      expect(out.endsWith('clip.mp4'), isTrue);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('Persian file name and Persian + emoji password', () async {
      final src = await makeFile('data.bin', 3000);
      const password = 'رمز-عبور-قوی-۱۲۳-🔐';
      final enc = await encrypt(src, password: password, name: 'گزارش نهایی.pdf');
      final out = await decrypt(enc, password: password);
      expect(out.endsWith('گزارش نهایی.pdf'), isTrue);
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('empty file roundtrips and is authenticated', () async {
      final src = await makeFile('empty.bin', 0);
      final enc = await encrypt(src);
                                    
      expect(await File(enc).length(), await headerLength(enc) + 16);
      final out = await decrypt(enc);
      expect(await File(out).length(), 0);
    });
  });

  group('empty file is not a free pass', () {
    test('wrong password is rejected', () async {
      final src = await makeFile('empty.bin', 0);
      final enc = await encrypt(src);
      await expectLater(
          decrypt(enc, password: 'definitely-not-the-key'),
          throwsA(isA<WrongPasswordException>()));
    });

    test('renaming the file in the header is detected', () async {
      final src = await makeFile('empty.bin', 0);
      final enc = await encrypt(src, name: 'aaaa.txt');
      final bad = await tamper(enc, (b) {
                                                                              
                                                           
        b[40] ^= 0x01;
        return b;
      });
      await expectLater(decrypt(bad), throwsA(isA<SaltyxException>()));
    });
  });

  group('security', () {
    test('wrong password fails with authentication error', () async {
      final src = await makeFile('a.bin', 1000);
      final enc = await encrypt(src, password: 'right-password');
      await expectLater(decrypt(enc, password: 'wrong-password'),
          throwsA(isA<WrongPasswordException>()));
    });

    test('wrong password leaves no output file behind', () async {
      final src = await makeFile('a.bin', 1000);
      final enc = await encrypt(src, password: 'right-password');
      final before = (await strayFiles({})).toSet();
      await expectLater(
          decrypt(enc, password: 'wrong-password'), throwsA(isA<SaltyxException>()));
      expect(await strayFiles(before), isEmpty);
    });

    test('corrupted ciphertext fails', () async {
      final src = await makeFile('b.bin', 1000);
      final enc = await encrypt(src, password: 'right-password');
      final bad = await tamper(enc, (b) {
        b[b.length - 5] ^= 0xFF;                                    
        return b;
      });
      await expectLater(decrypt(bad, password: 'right-password'),
          throwsA(isA<SaltyxException>()));
    });

    test('truncated file is rejected', () async {
      final src = await makeFile('t.bin', 5000);
      final enc = await encrypt(src);
      final bad = await tamper(enc, (b) => Uint8List.sublistView(b, 0, b.length - 20));
      await expectLater(decrypt(bad), throwsA(isA<SaltyxException>()));
    });

    test('appended bytes are rejected', () async {
      final src = await makeFile('x.bin', 5000);
      final enc = await encrypt(src);
      final bad = await tamper(enc, (b) => Uint8List.fromList([...b, 0x00]));
      await expectLater(decrypt(bad), throwsA(isA<TamperedFileException>()));
    });

    test('dropping the last chunk of a multi-chunk file is rejected', () async {
      final src = await makeFile('m.bin', CryptoParams.chunkSize * 2 + 10);
      final enc = await encrypt(src);
      final hl = await headerLength(enc);
      final bad = await tamper(enc, (b) {
                                                               
        final end = hl + 2 * (CryptoParams.chunkSize + CryptoParams.tagBytes);
        return Uint8List.sublistView(b, 0, end);
      });
      await expectLater(decrypt(bad), throwsA(isA<TamperedFileException>()));
    });

    test('swapping two chunks is rejected and leaves no output', () async {
      final src = await makeFile('s.bin', CryptoParams.chunkSize * 2 + 10);
      final enc = await encrypt(src);
      final hl = await headerLength(enc);
      const full = CryptoParams.chunkSize + CryptoParams.tagBytes;
      final bad = await tamper(enc, (b) {
        final c0 = Uint8List.fromList(b.sublist(hl, hl + full));
        final c1 = Uint8List.fromList(b.sublist(hl + full, hl + 2 * full));
        b.setRange(hl, hl + full, c1);
        b.setRange(hl + full, hl + 2 * full, c0);
        return b;
      });
      final before = (await strayFiles({})).toSet();
      await expectLater(decrypt(bad), throwsA(isA<SaltyxException>()));
      expect(await strayFiles(before), isEmpty);
    });

    test('tampered header fields are detected (name, mime, nonce, salt)', () async {
      final src = await makeFile('h.bin', 2000);
      final enc = await encrypt(src, name: 'hello.bin', mime: 'text/plain');
      final bytes = await File(enc).readAsBytes();
      final (hdr, hl) = SaltyxHeader.fromBytes(bytes);
      const nameStart = 6 + 1 + 1 + 4 + 16 + 4 + 1 + 4 + 1 + 2;
      final mimeStart = nameStart + hdr.originalName.length + 2;
      final positions = {
        'name': nameStart,
        'mime': mimeStart,
        'baseNonce': 6 + 1 + 1 + 4 + 16,
        'salt': 6 + 1 + 1 + 4,
      };
      for (final e in positions.entries) {
        expect(e.value, lessThan(hl));
        final bad = await tamper(enc, (b) {
          b[e.value] ^= 0x01;
          return b;
        });
        await expectLater(decrypt(bad), throwsA(isA<SaltyxException>()),
            reason: 'flipping ${e.key} must be detected');
      }
    });

    test('forged iteration count is rejected before any KDF work', () async {
      final src = await makeFile('i.bin', 100);
      final enc = await encrypt(src);
      final bad = await tamper(enc, (b) {
                                                                         
        b.setRange(33, 37, [0xFF, 0xFF, 0xFF, 0xFF]);
        return b;
      });
      final sw = Stopwatch()..start();
      await expectLater(decrypt(bad), throwsA(isA<InvalidContainerException>()));
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });

    test('forged chunk size is rejected', () async {
      final src = await makeFile('c.bin', 100);
      final enc = await encrypt(src);
      final bad = await tamper(enc, (b) {
        b.setRange(8, 12, [0x7F, 0xFF, 0xFF, 0xFF]);                   
        return b;
      });
      await expectLater(decrypt(bad), throwsA(isA<InvalidContainerException>()));
    });

    test('garbage file is not a valid container', () async {
      final f = File('${tmp.path}/junk.foggy');
      await f.writeAsBytes(List.filled(500, 7));
      await expectLater(decrypt(f.path), throwsA(isA<InvalidContainerException>()));
    });

    test('path separators in the stored name cannot escape the output dir', () async {
      final src = await makeFile('p.bin', 100);
      final enc = await encrypt(src, name: '../../evil.txt');
      final out = await decrypt(enc);
      expect(File(out).parent.path, tmp.path);
    });

    test('dot-only names fall back to a safe name', () async {
      final src = await makeFile('d.bin', 100);
      final enc = await encrypt(src, name: '..');
      final out = await decrypt(enc);
      expect(out.endsWith('restored.bin'), isTrue);
    });
  });

  group('password normalization', () {
    test('Arabic yeh/kaf and digits are equivalent to the Persian forms', () async {
      final src = await makeFile('n.bin', 500);
                                                                      
      final enc = await encrypt(src, password: 'علي-كليد-١٢٣-abc');
      final out = await decrypt(enc, password: 'علی-کلید-123-abc');
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('zero-width / bidi marks added by messengers are ignored', () async {
      final src = await makeFile('z.bin', 500);
      final enc = await encrypt(src, password: 'plain-password-1234');
      final out = await decrypt(enc, password: 'plain\u200C-pass\u200Fword-\u200B1234');
      expect(await filesEqual(src.path, out), isTrue);
    });

    test('candidates: plain ASCII has one, Arabic forms have two', () {
      expect(CryptoEngine.passwordCandidates('abc-123'), ['abc-123']);
      expect(CryptoEngine.passwordCandidates('علي').length, 2);
      expect(CryptoEngine.passwordCandidates('علي').first, 'علی');
    });
  });

  group('cancellation', () {
    test('cancelled encryption removes every partial file', () async {
      final src = await makeFile('cancel.bin', CryptoParams.chunkSize * 2);
      final before = (await strayFiles({})).toSet();
      await expectLater(
        CryptoEngine.encryptFile(
          inputPath: src.path,
          outputPath: '${tmp.path}/cancel.foggy',
          password: pw,
          contentType: SaltyxContentType.file,
          originalName: 'cancel.bin',
          mimeType: 'application/octet-stream',
          isCancelled: () => true,
        ),
        throwsA(isA<OperationCancelledException>()),
      );
      expect(await strayFiles(before), isEmpty);
    });

    test('cancelled decryption removes the partial output', () async {
      final src = await makeFile('cancel2.bin', CryptoParams.chunkSize * 2 + 5);
      final enc = await encrypt(src);
      final before = (await strayFiles({})).toSet();
      var calls = 0;
      await expectLater(
        CryptoEngine.decryptFile(
          inputPath: enc,
          outputDir: tmp.path,
          password: pw,
                                                                            
          isCancelled: () => ++calls > 2,
        ),
        throwsA(isA<OperationCancelledException>()),
      );
      expect(await strayFiles(before), isEmpty);
    });
  });
}

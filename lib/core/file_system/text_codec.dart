import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../errors/app_exceptions.dart';

                                                                   
                                          
   
                                                                              
                                                                             
                                                                           
                                                                        
                                                           
   
                                                                             
                                                                        
                                                                       
                                              
class TextCodec {
  TextCodec._();

  static const prefix = 'FOGGY1:';

  static final RegExp _prefixRe = RegExp('^(FOGGY1|SLTX1):');

                                                                 
  static const int _flushEvery = 8 * 1024 * 1024;

                                                              
     
                                                                          
                                                                             
                                                         
  static Future<int> containerToTextFile(
    String containerPath,
    String textPath, {
    bool Function()? isCancelled,
  }) async {
    final recv = ReceivePort();
    final errPort = ReceivePort();
    final exitPort = ReceivePort();
    final result = Completer<int>();
    Isolate? iso;
    Timer? poll;

    void finish({int? size, Object? error}) {
      if (result.isCompleted) return;
      if (error == null) {
        result.complete(size ?? 0);
      } else {
        result.completeError(error);
      }
    }

    recv.listen((m) {
      if (m is! List || m.isEmpty) return;
      switch (m[0]) {
        case 'ok':
          finish(size: m[1] as int);
        case 'full':
          finish(error: StorageFullException());
        case 'err':
          finish(error: UnexpectedException('could not read or write the file'));
      }
    });
    errPort.listen((_) => finish(error: UnexpectedException('the conversion crashed')));
    exitPort.listen((_) {
                                                                    
      Future.delayed(const Duration(milliseconds: 150), () {
        finish(error: UnexpectedException('the conversion stopped unexpectedly'));
      });
    });

    try {
      if (isCancelled != null && isCancelled()) throw OperationCancelledException();
      iso = await Isolate.spawn(
        _toTextWorker,
        <Object>[recv.sendPort, containerPath, textPath],
        onError: errPort.sendPort,
        onExit: exitPort.sendPort,
      );
      if (isCancelled != null) {
        poll = Timer.periodic(const Duration(milliseconds: 150), (_) {
          if (isCancelled()) {
            iso?.kill(priority: Isolate.immediate);
            finish(error: OperationCancelledException());
          }
        });
      }
      return await result.future;
    } catch (_) {
      try {
        final f = File(textPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
      rethrow;
    } finally {
      poll?.cancel();
      iso?.kill(priority: Isolate.beforeNextEvent);
      recv.close();
      errPort.close();
      exitPort.close();
    }
  }

                                                                        
  static Future<int> _toText(String containerPath, String textPath) async {
    final out = File(textPath).openWrite();
    out.write(prefix);
    final raf = await File(containerPath).open();
    var sinceFlush = 0;
    try {
      const step = 3 * 256 * 1024;                                          
      final buf = Uint8List(step);
      while (true) {
                                                                         
                                                                           
                                                                       
        final n = await _fill(raf, buf);
        if (n == 0) break;
        final text = base64.encode(Uint8List.sublistView(buf, 0, n));
        out.write(text);
        sinceFlush += text.length;
        if (sinceFlush >= _flushEvery) {
          await out.flush();
          sinceFlush = 0;
        }
        if (n < step) break;
      }
    } finally {
      await raf.close();
    }
    await out.flush();
    await out.close();
    return File(textPath).length();
  }

                                                                              
     
                                                                              
                                                                               
                                                                            
  static Future<void> textFileToContainerFile(
    String textPath,
    String containerPath, {
    void Function(int done, int total)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final recv = ReceivePort();
    final errPort = ReceivePort();
    final exitPort = ReceivePort();
    final result = Completer<void>();
    Isolate? iso;
    Timer? poll;

    void finish([Object? error]) {
      if (result.isCompleted) return;
      if (error == null) {
        result.complete();
      } else {
        result.completeError(error);
      }
    }

    recv.listen((m) {
      if (m is! List || m.isEmpty) return;
      switch (m[0]) {
        case 'p':
          onProgress?.call(m[1] as int, m[2] as int);
        case 'ok':
          finish();
        case 'bad':
          finish(InvalidContainerException(m[1] as String));
        case 'full':
          finish(StorageFullException());
        case 'err':
          finish(UnexpectedException('could not read or write the file'));
      }
    });
    errPort.listen((_) => finish(UnexpectedException('the conversion crashed')));
    exitPort.listen((_) {
                                                                    
      Future.delayed(const Duration(milliseconds: 150), () {
        finish(UnexpectedException('the conversion stopped unexpectedly'));
      });
    });

    try {
      iso = await Isolate.spawn(
        _convertWorker,
        <Object>[recv.sendPort, textPath, containerPath],
        onError: errPort.sendPort,
        onExit: exitPort.sendPort,
      );
      if (isCancelled != null) {
        poll = Timer.periodic(const Duration(milliseconds: 150), (_) {
          if (isCancelled()) {
            iso?.kill(priority: Isolate.immediate);
            finish(OperationCancelledException());
          }
        });
      }
      await result.future;
    } catch (_) {
      try {
        final f = File(containerPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
      rethrow;
    } finally {
      poll?.cancel();
      iso?.kill(priority: Isolate.beforeNextEvent);
      recv.close();
      errPort.close();
      exitPort.close();
    }
  }

                                                                         
  static Future<void> _convert(
    String textPath,
    String containerPath,
    void Function(int done, int total) progress,
  ) async {
    final src = File(textPath);
    final total = await src.length();
    final out = File(containerPath).openWrite();
    final raf = await src.open();
    var failed = false;
    try {
      var carry = '';
      var first = true;
      var read = 0;
      var sinceFlush = 0;
      final buf = Uint8List(1024 * 1024);
      final scratch = Uint8List(1024 * 1024);
      while (true) {
        final n = await _fill(raf, buf);
        if (n == 0) break;
        read += n;
        var s = carry + _keepBase64(buf, n, scratch);
        if (first) {
          s = s.replaceFirst(_prefixRe, '');
          first = false;
        }
        s = s.replaceAll(':', '');                                
        final usable = s.length - (s.length % 4);
        carry = s.substring(usable);
        if (usable > 0) {
          final bytes = base64.decode(s.substring(0, usable));
          out.add(bytes);
          sinceFlush += bytes.length;
          if (sinceFlush >= _flushEvery) {
            await out.flush();                                                 
            sinceFlush = 0;
          }
        }
        progress(read, total);
        if (n < buf.length) break;
      }
      if (carry.isNotEmpty) out.add(base64.decode(base64.normalize(carry)));
    } on FormatException {
      failed = true;
    } finally {
      await raf.close();
    }
    await out.flush();
    await out.close();
    if (failed) {
      try { await File(containerPath).delete(); } catch (_) {}
      throw const FormatException('invalid base64');
    }
  }

                                                                              
                                                                        
  static String _keepBase64(Uint8List buf, int n, Uint8List scratch) {
    var k = 0;
    for (var i = 0; i < n; i++) {
      final c = buf[i];
      final ok = (c >= 0x41 && c <= 0x5A) ||       
          (c >= 0x61 && c <= 0x7A) ||       
          (c >= 0x30 && c <= 0x39) ||       
          c == 0x2B || c == 0x2F || c == 0x3D ||         
          c == 0x3A;     
      if (ok) scratch[k++] = c;
    }
    return String.fromCharCodes(Uint8List.sublistView(scratch, 0, k));
  }

                                                                      
                                                 
  static Future<int> _fill(RandomAccessFile raf, Uint8List buf) async {
    var got = 0;
    while (got < buf.length) {
      final r = await raf.readInto(buf, got, buf.length);
      if (r <= 0) break;
      got += r;
    }
    return got;
  }
}

                                                                
Future<void> _convertWorker(List<Object> args) async {
  final port = args[0] as SendPort;
  final textPath = args[1] as String;
  final containerPath = args[2] as String;
  try {
    await TextCodec._convert(
        textPath, containerPath, (d, t) => port.send(['p', d, t]));
    port.send(['ok']);
  } on FormatException {
    port.send(['bad', 'This text is not a valid encoded message.']);
  } on FileSystemException catch (e) {
    port.send([e.osError?.errorCode == 28              ? 'full' : 'err']);
  } catch (_) {
    port.send(['err']);
  }
}

                                                            
Future<void> _toTextWorker(List<Object> args) async {
  final port = args[0] as SendPort;
  try {
    final size = await TextCodec._toText(args[1] as String, args[2] as String);
    port.send(['ok', size]);
  } on FileSystemException catch (e) {
    port.send([e.osError?.errorCode == 28              ? 'full' : 'err']);
  } catch (_) {
    port.send(['err']);
  }
}

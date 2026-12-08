import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../crypto/crypto_engine.dart';
import '../crypto/saltyx_header.dart';
import '../errors/app_exceptions.dart';
import 'media_saver.dart';
import 'text_codec.dart';

class Progress {
  final int processed;
  final int total;
  final bool done;
  final String? resultPath;
  final Object? error;
  const Progress(this.processed, this.total, {this.done = false, this.resultPath, this.error});

  double get fraction => total <= 0 ? 0 : (processed / total).clamp(0.0, 1.0);
}

                                                   
                                                                          
class CryptoService {
  CancelToken? _token;

  bool _busy = false;

                                                                             
                                                                       
                                                                        
                                                         
  bool get isBusy => _busy;

  Future<T> _exclusive<T>(Future<T> Function() body) async {
    if (_busy) throw BusyException();
    _busy = true;
    _cancelRequested = false;
    try {
      return await body();
    } finally {
      _busy = false;
      _cancelRequested = false;
    }
  }

                                                                           
                                                                           
                                                                     
  Future<void> _ensureSpace(int needBytes) async {
    int? free;
    try {
      final dir = await getApplicationDocumentsDirectory();
      free = await MediaSaver.freeSpace(dir.path);
    } catch (_) {
      return;
    }
    if (free != null && free < needBytes) throw StorageFullException();
  }

  static const int _spaceMargin = 64 * 1024 * 1024;

  Future<String> _encrypt({
    required String inputPath,
    required SaltyxContentType contentType,
    required String originalName,
    required String mimeType,
    required String password,
    required void Function(Progress) onProgress,
  }) async {
    return _run(
      job: _Job.encrypt(
        outputDir: (await getApplicationDocumentsDirectory()).path,
        inputPath: inputPath,
        contentType: contentType,
        originalName: originalName,
        mimeType: mimeType,
        password: password,
      ),
      totalBytes: await _fileLength(inputPath),
      onProgress: onProgress,
    );
  }

  Future<String> _decrypt({
    required String inputPath,
    required String password,
    required void Function(Progress) onProgress,
  }) async {
    return _run(
      job: _Job.decrypt(
        inputPath: inputPath,
        password: password,
        outputDir: (await getApplicationDocumentsDirectory()).path,
      ),
      totalBytes: await _fileLength(inputPath),
      onProgress: onProgress,
    );
  }

                                                                                
  Future<EncodedResult> encodeToText({
    required String inputPath,
    required SaltyxContentType contentType,
    required String originalName,
    required String mimeType,
    required String password,
    required void Function(Progress) onProgress,
  }) =>
      _exclusive(() async {
                                                           
        await _ensureSpace(
            (await _fileLength(inputPath)) * 5 ~/ 2 + _spaceMargin);
        final container = await _encrypt(
          inputPath: inputPath,
          contentType: contentType,
          originalName: originalName,
          mimeType: mimeType,
          password: password,
          onProgress: onProgress,
        );
        String? textPath;
        try {
          if (_cancelRequested) throw OperationCancelledException();
          final dir = await getApplicationDocumentsDirectory();
          textPath = '${dir.path}/encoded_${DateTime.now().millisecondsSinceEpoch}.txt';
          final chars = await TextCodec.containerToTextFile(
            container,
            textPath,
            isCancelled: () => _cancelRequested,
          );
          return EncodedResult(textPath, chars);
        } catch (_) {
                                                            
          if (textPath != null) {
            try { await File(textPath).delete(); } catch (_) {}
          }
          rethrow;
        } finally {
          try { await File(container).delete(); } catch (_) {}
        }
      });

                                                                              
     
                                                                          
                                                                          
  Future<String> decodeFromText({
    required String textFilePath,
    required String password,
    required void Function(Progress) onProgress,
  }) =>
      _exclusive(() async {
                                                                               
        await _ensureSpace(
            (await _fileLength(textFilePath)) * 3 ~/ 2 + _spaceMargin);
        final dir = await getTemporaryDirectory();
        final container = '${dir.path}/in_${DateTime.now().millisecondsSinceEpoch}.foggy';
        try {
          await TextCodec.textFileToContainerFile(
            textFilePath,
            container,
            onProgress: (done, total) =>
                onProgress(Progress(total <= 0 ? 0 : done * 100 ~/ total, 1000)),
            isCancelled: () => _cancelRequested,
          );
          if (_cancelRequested) throw OperationCancelledException();
          return await _decrypt(
            inputPath: container,
            password: password,
            onProgress: (p) =>
                onProgress(Progress(100 + (p.fraction * 900).round(), 1000)),
          );
        } finally {
          try { await File(container).delete(); } catch (_) {}
        }
      });

                                                                            
                                                   
  bool _cancelRequested = false;

  SendPort? _workerPort;
  Isolate? _isolate;
  bool _keyReady = false;
  void Function(Object)? _failCurrent;

                              
                                                                          
                               
                                                                          
                                                                        
  void cancel() {
    if (!_busy) return;                                                    
    _cancelRequested = true;
    final token = _token;
    if (token == null) return;
    token.cancel();
    _workerPort?.send(null);
    if (!_keyReady) {
      _isolate?.kill(priority: Isolate.immediate);
      _failCurrent?.call(OperationCancelledException());
    }
  }

  Future<String> _run({
    required _Job job,
    required int totalBytes,
    required void Function(Progress) onProgress,
  }) async {
    final token = _token = CancelToken();
    _keyReady = false;
    _workerPort = null;
    final port = ReceivePort();
    final errPort = ReceivePort();
    final exitPort = ReceivePort();
    final done = Completer<String>();

    void fail(Object e) {
      if (!done.isCompleted) done.completeError(e);
    }

    _failCurrent = fail;

    port.listen((msg) {
      if (msg is SendPort) {
        _workerPort = msg;
        if (token.cancelled) msg.send(null);
        return;
      }
      if (msg is! List || msg.isEmpty) return;
      switch (msg[0]) {
        case 'ready':
          _keyReady = true;
          if (token.cancelled) _workerPort?.send(null);
        case 'progress':
          onProgress(Progress(msg[1] as int, totalBytes));
        case 'done':
          if (!done.isCompleted) done.complete(msg[1] as String);
        case 'error':
          fail(msg[1] as Object);
      }
    });
                                                                            
    errPort.listen((_) => fail(UnexpectedException('the worker crashed')));
    exitPort.listen((_) {
                                                                      
      Future.delayed(const Duration(milliseconds: 150), () {
        fail(token.cancelled
            ? OperationCancelledException()
            : UnexpectedException('the worker stopped unexpectedly'));
      });
    });

    try {
      _isolate = await Isolate.spawn(
        _worker,
        (port.sendPort, job),
        onError: errPort.sendPort,
        onExit: exitPort.sendPort,
        errorsAreFatal: true,
      );
      return await done.future;
    } finally {
      token.cancelled = true;                                               
      _workerPort?.send(null);
      _isolate?.kill(priority: Isolate.beforeNextEvent);
      port.close();
      errPort.close();
      exitPort.close();
      _isolate = null;
      _workerPort = null;
      _failCurrent = null;
      _token = null;
    }
  }

  static Future<int> _fileLength(String p) async {
    final file = File(p);
    return file.exists().then((e) => e ? file.length() : 0);
  }
}

class EncodedResult {
  final String textPath;
  final int chars;
  const EncodedResult(this.textPath, this.chars);
}

                                                                          
final cryptoServiceProvider = Provider<CryptoService>((ref) => CryptoService());

class CancelToken {
  bool cancelled = false;
  void cancel() => cancelled = true;
}

                         

class _Job {
  final bool isEncrypt;
  final String inputPath;
  final String password;
  final SaltyxContentType? contentType;
  final String? originalName;
  final String? mimeType;
  final String outputDir;

  const _Job._(this.isEncrypt, this.inputPath, this.password,
      this.contentType, this.originalName, this.mimeType, this.outputDir);

  factory _Job.encrypt({
    required String inputPath,
    required SaltyxContentType contentType,
    required String originalName,
    required String mimeType,
    required String password,
    required String outputDir,
  }) =>
      _Job._(true, inputPath, password, contentType, originalName, mimeType, outputDir);

  factory _Job.decrypt(
          {required String inputPath,
          required String password,
          required String outputDir}) =>
      _Job._(false, inputPath, password, null, null, null, outputDir);
}

Future<void> _worker((SendPort, _Job) args) async {
  final (mainPort, job) = args;
  final reply = ReceivePort();
  mainPort.send(reply.sendPort);

  var cancelled = false;
  reply.listen((msg) {
    if (msg == null) cancelled = true;
  });

  bool isCancelled() => cancelled;
  void progress(int p, int t) => mainPort.send(['progress', p]);
  void ready() => mainPort.send(['ready']);

  try {
    if (job.isEncrypt) {
      final outPath = '${job.outputDir}/${_stripExt(job.originalName ?? 'file')}.foggy';
      final result = await CryptoEngine.encryptFile(
        inputPath: job.inputPath,
        outputPath: outPath,
        password: job.password,
        contentType: job.contentType!,
        originalName: job.originalName!,
        mimeType: job.mimeType!,
        onProgress: progress,
        isCancelled: isCancelled,
        onKeyReady: ready,
      );
      mainPort.send(['done', result]);
    } else {
      final result = await CryptoEngine.decryptFile(
        inputPath: job.inputPath,
        outputDir: job.outputDir,
        password: job.password,
        onProgress: progress,
        isCancelled: isCancelled,
        onKeyReady: ready,
      );
      mainPort.send(['done', result]);
    }
  } catch (e) {
                                                  
    mainPort.send(['error', e is SaltyxException ? e : UnexpectedException()]);
  } finally {
    reply.close();
  }
}

String _stripExt(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}
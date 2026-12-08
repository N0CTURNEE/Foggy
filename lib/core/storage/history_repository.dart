import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

class HistoryEntry {
  final String fileName;                               
  final String type;                                
  final int sizeBytes;
  final DateTime date;
  final bool wasEncrypt;                                       
  final bool success;

                                                          
  final String? encodedPath;

                                                                             
                                                                            
                                                                
  final String? key;

                                                                
  final String? resultPath;

  HistoryEntry({
    required this.fileName,
    required this.type,
    required this.sizeBytes,
    required this.date,
    required this.wasEncrypt,
    required this.success,
    this.encodedPath,
    this.key,
    this.resultPath,
  });

                                                                     
  bool get hasContent =>
      success && (wasEncrypt ? encodedPath != null : resultPath != null);

  Map<String, dynamic> toJson() => {
        'fileName': fileName,
        'type': type,
        'sizeBytes': sizeBytes,
        'date': date.toIso8601String(),
        'wasEncrypt': wasEncrypt,
        'success': success,
        if (encodedPath != null) 'encodedPath': encodedPath,
        if (key != null) 'key': key,
        if (resultPath != null) 'resultPath': resultPath,
      };

                                                                         
  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        fileName: j['fileName'] as String,
        type: j['type'] as String,
        sizeBytes: j['sizeBytes'] as int,
        date: DateTime.parse(j['date'] as String),
        wasEncrypt: j['wasEncrypt'] as bool,
        success: j['success'] as bool,
        encodedPath: j['encodedPath'] as String?,
        key: j['key'] as String?,
        resultPath: j['resultPath'] as String?,
      );
}

class HistoryRepository {
  static const _maxEntries = 200;
  File? _file;

                                                                          
                                             
  Future<void> _queue = Future.value();
  Future<T> _locked<T>(Future<T> Function() body) {
    final run = _queue.then((_) => body());
    _queue = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<File> _storage() async {
    if (_file != null) return _file!;
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/foggy_history.json');
    return _file!;
  }

  Future<Directory> _filesDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory('${dir.path}/foggy_history_files');
  }

                                                                            
                                                                                 
  Future<String> storeFile(String path) async {
    final root = await _filesDir();
    final sub = Directory('${root.path}/${DateTime.now().microsecondsSinceEpoch}');
    await sub.create(recursive: true);
    final name = path.split(RegExp(r'[/\\]')).last;
    final target = '${sub.path}/$name';
    final src = File(path);
    try {
      await src.rename(target);
    } on FileSystemException {
      await src.copy(target);                               
      await src.delete();
    }
    return target;
  }

  Future<List<HistoryEntry>> loadAll() async {
    final f = await _storage();
    if (!await f.exists()) return [];
    try {
      final list = jsonDecode(await f.readAsString()) as List;
      final out = <HistoryEntry>[];
      for (final e in list) {
                                                          
        try {
          out.add(HistoryEntry.fromJson((e as Map).cast<String, dynamic>()));
        } catch (_) {}
      }
      return out.reversed.toList();
    } catch (_) {
      return [];                                                         
    }
  }

  Future<void> add(HistoryEntry entry) => _locked(() async {
        final entries = await _raw(forWrite: true);
        entries.add(entry.toJson());
        if (entries.length > _maxEntries) {
          final removed = entries.sublist(0, entries.length - _maxEntries);
          entries.removeRange(0, entries.length - _maxEntries);
          for (final r in removed) {
            await _deleteFilesOf(r);
          }
        }
        await _write(entries);
      });

                                                                           
                                                                              
                               
  Future<bool> tryAdd(HistoryEntry entry) async {
    try {
      await add(entry);
      return true;
    } catch (_) {
      return false;
    }
  }

                                                                       
  Future<void> removeKey(HistoryEntry entry) => _locked(() async {
        final entries = await _raw(forWrite: true);
        final stamp = entry.date.toIso8601String();
        var changed = false;
        for (final e in entries) {
          if (e['date'] == stamp && e.containsKey('key')) {
            e.remove('key');
            changed = true;
          }
        }
        if (changed) await _write(entries);
      });

                                                                        
                                        
  Future<void> remove(HistoryEntry entry) => _locked(() async {
        final entries = await _raw(forWrite: true);
        final stamp = entry.date.toIso8601String();
        final keep = <Map<String, dynamic>>[];
        for (final e in entries) {
          if (e['date'] == stamp) {
            await _deleteFilesOf(e);
          } else {
            keep.add(e);
          }
        }
        await _write(keep);
      });

                                                                           
  Future<void> _write(List<Map<String, dynamic>> entries) async {
    final f = await _storage();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(entries), flush: true);
    await tmp.rename(f.path);
  }

  Future<void> clear() => _locked(() async {
        final f = await _storage();
        if (await f.exists()) await f.delete();
        final dir = await _filesDir();
        if (await dir.exists()) {
          try { await dir.delete(recursive: true); } catch (_) {}
        }
      });

  Future<void> _deleteFilesOf(Map<String, dynamic> e) async {
    for (final k in ['encodedPath', 'resultPath']) {
      final p = e[k] as String?;
      if (p == null) continue;
      try {
        await File(p).delete();
        await File(p).parent.delete();                    
      } catch (_) {}
    }
  }

                                                                           
                                                                             
                  
  Future<List<Map<String, dynamic>>> _raw({bool forWrite = false}) async {
    final f = await _storage();
    if (!await f.exists()) return [];
    try {
      return (jsonDecode(await f.readAsString()) as List)
          .cast<Map<String, dynamic>>();
    } catch (_) {
      if (forWrite) {
        try { await f.rename('${f.path}.corrupt'); } catch (_) {}
      }
      return [];
    }
  }
}

final historyRepositoryProvider =
    Provider<HistoryRepository>((ref) => HistoryRepository());

final historyProvider =
    FutureProvider<List<HistoryEntry>>((ref) async {
  final list = await ref.watch(historyRepositoryProvider).loadAll();
  return list;
});

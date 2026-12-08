import 'dart:io';

import 'package:path_provider/path_provider.dart';

                                                              
class Cleanup {
  Cleanup._();

  static String _norm(String p) => p.replaceAll('\\', '/');

                                                                          
                                                                        
  static Future<void> deletePicked(String? path) async {
    if (path == null) return;
    try {
      final cache = _norm((await getTemporaryDirectory()).path);
      final p = _norm(path);
      if (p.startsWith('$cache/picked/')) {
        final f = File(path);
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
  }

                                                                    
                                                                           
                         
  static Future<void> removeStaleFiles() async {
    try {
      final cache = await getTemporaryDirectory();
      final picked = Directory('${cache.path}/picked');
      if (await picked.exists()) {
                                                                               
                                                                              
        final limit = DateTime.now().subtract(const Duration(minutes: 10));
        await for (final e in picked.list()) {
          try {
            if (e is File && (await e.lastModified()).isAfter(limit)) continue;
            await e.delete(recursive: true);
          } catch (_) {}
        }
      }
      await for (final e in cache.list()) {
        final n = _norm(e.path).split('/').last;
        if (e is File && n.startsWith('in_') && n.endsWith('.foggy')) {
          await e.delete();
        }
      }
    } catch (_) {}
    try {
      final docs = await getApplicationDocumentsDirectory();
      await for (final e in docs.list()) {
        if (e is! File) continue;
        final n = _norm(e.path).split('/').last;
        if (n.endsWith('.foggy') ||
            n.endsWith('.foggy.tmp') ||
            n.endsWith('.foggy.part') ||
            (n.startsWith('encoded_') && n.endsWith('.txt'))) {
          await e.delete();
        }
      }
    } catch (_) {}
  }
}

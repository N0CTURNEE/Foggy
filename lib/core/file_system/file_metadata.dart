import 'dart:io';

import '../crypto/saltyx_header.dart';
import 'media_saver.dart';

class FileMeta {
  final String path;
  final String name;
  final int sizeBytes;
  final String mimeType;

  const FileMeta({
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.mimeType,
  });

  SaltyxContentType get contentType {
    final m = mimeType.toLowerCase();
    if (m.startsWith('image/')) return SaltyxContentType.image;
    if (m.startsWith('video/')) return SaltyxContentType.video;
    return SaltyxContentType.file;
  }
}

class FileSelectionService {
                                                                  
  Future<FileMeta?> pickImage({String target = ''}) async {
    final x = await MediaSaver.pick('image', target: target);
    if (x == null) return null;
    return FileMeta(
      path: x.path,
      name: x.name,
      sizeBytes: x.size > 0 ? x.size : await File(x.path).length(),
      mimeType: _mimeFor(x, 'image/', 'image/jpeg'),
    );
  }

                                                                  
  Future<FileMeta?> pickVideo({String target = ''}) async {
    final x = await MediaSaver.pick('video', target: target);
    if (x == null) return null;
    return FileMeta(
      path: x.path,
      name: x.name,
      sizeBytes: x.size > 0 ? x.size : await File(x.path).length(),
      mimeType: _mimeFor(x, 'video/', 'video/mp4'),
    );
  }

                                                                           
  Future<FileMeta?> pickAnyFile({String target = ''}) async {
    final x = await MediaSaver.pick('file', target: target);
    if (x == null) return null;
    return FileMeta(
      path: x.path,
      name: x.name,
      sizeBytes: x.size > 0 ? x.size : await File(x.path).length(),
      mimeType: _guessMime(x.name, x.mime ?? 'application/octet-stream'),
    );
  }

                                                                    
  static Future<FileMeta> fromRecovered(NativePick x) async {
    final size = x.size > 0 ? x.size : await File(x.path).length();
    final String mime;
    switch (x.kind) {
      case 'image':
        mime = _mimeFor(x, 'image/', 'image/jpeg');
      case 'video':
        mime = _mimeFor(x, 'video/', 'video/mp4');
      default:
        mime = _guessMime(x.name, x.mime ?? 'application/octet-stream');
    }
    return FileMeta(path: x.path, name: x.name, sizeBytes: size, mimeType: mime);
  }

                                                                          
                                                                            
  static String _mimeFor(NativePick x, String family, String fallback) {
    final m = x.mime;
    if (m != null && m.toLowerCase().startsWith(family)) return m;
    return _guessMime(x.name, fallback);
  }

  static String _guessMime(String name, String fallback) {
    final ext = name.contains('.')
        ? name.substring(name.lastIndexOf('.') + 1).toLowerCase()
        : '';
    const map = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
      'webp': 'image/webp', 'heic': 'image/heic', 'heif': 'image/heif',
      'mp4': 'video/mp4', 'mov': 'video/quicktime', 'mkv': 'video/x-matroska',
      'avi': 'video/x-msvideo', 'webm': 'video/webm',
      'pdf': 'application/pdf', 'zip': 'application/zip',
      'txt': 'text/plain', 'json': 'application/json',
      'mp3': 'audio/mpeg', 'm4a': 'audio/mp4', 'wav': 'audio/wav',
      'ogg': 'audio/ogg', 'flac': 'audio/flac', 'aac': 'audio/aac',
    };
    return map[ext] ?? fallback;
  }
}
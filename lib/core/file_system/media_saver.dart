import 'package:flutter/services.dart';

                                                                       
                                                             
class MediaSaver {
  MediaSaver._();
  static const _ch = MethodChannel('foggy/media');

                                                                        
                                                                               
                                                   
                                                                               
                       
  static Future<String> save(String path, {String? name}) async {
    final fileName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : path.split(RegExp(r'[/\\]')).last;
    final r =
        await _ch.invokeMethod<String>('save', {'path': path, 'name': fileName});
    return r ?? 'downloads';
  }

                                                                     
  static Future<int?> freeSpace(String path) async {
    final r = await _ch.invokeMethod<num>('freeSpace', {'path': path});
    return r?.toInt();
  }

                                                                           
                                                                            
                                                                 
  static Future<bool> openUrl(String url) async {
    final r = await _ch.invokeMethod<bool>('openUrl', {'url': url});
    return r ?? false;
  }

                                                                              
                                               
                                                              
                                                              
                                                                       
     
                                                                              
                                                                              
                                                                 
  static Future<NativePick?> pick(String type, {String target = ''}) async {
    final r = await _ch
        .invokeMapMethod<String, dynamic>('pick', {'type': type, 'target': target});
    return _parse(r);
  }

                                                                           
                                                                           
                                                                            
                                                                             
  static Future<NativePick?> takeLostPick(String target) async {
    final r = await _ch.invokeMapMethod<String, dynamic>(
        'takeLostPick', {'target': target});
    if (r == null) return null;
    final err = r['error'] as String?;
    if (err != null) throw PlatformException(code: 'PICK_FAILED', message: err);
    return _parse(r);
  }

  static NativePick? _parse(Map<String, dynamic>? r) {
    if (r == null) return null;
    final path = r['path'] as String?;
    if (path == null) return null;
    return NativePick(
      path: path,
      name: (r['name'] as String?) ?? path.split(RegExp(r'[/\\]')).last,
      size: (r['size'] as num?)?.toInt() ?? 0,
      mime: r['mime'] as String?,
      kind: r['kind'] as String?,
    );
  }
}

class NativePick {
  final String path;
  final String name;
  final int size;
  final String? mime;
  final String? kind;                                                        
  const NativePick({
    required this.path,
    required this.name,
    required this.size,
    this.mime,
    this.kind,
  });
}

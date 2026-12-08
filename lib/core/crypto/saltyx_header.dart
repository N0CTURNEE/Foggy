import 'dart:convert';
import 'dart:typed_data';

import 'crypto_params.dart';

enum SaltyxContentType { image, video, file }

class SaltyxHeader {
  final int version;
  final SaltyxContentType contentType;
  final int chunkSize;
  final Uint8List salt;             
  final Uint8List baseNonce;       
  final int kdfId;
  final int iterations;
  final int algoId;
  final String originalName;                                        
  final String mimeType;
  final int originalSize;

  SaltyxHeader({
    required this.version,
    required this.contentType,
    required this.chunkSize,
    required this.salt,
    required this.baseNonce,
    required this.kdfId,
    required this.iterations,
    required this.algoId,
    required this.originalName,
    required this.mimeType,
    required this.originalSize,
  });

                                              
                                                                           
                                                                  
                                         
  Uint8List toBytes() {
    final name = utf8.encode(originalName);
    final mime = utf8.encode(mimeType);
    if (name.length > 0xFFFF || mime.length > 0xFFFF) {
      throw ArgumentError('name/mime too long');
    }
    final b = BytesBuilder(copy: false);
    b.add(CryptoParams.magic);
    b.addByte(version);
    b.addByte(_ctypeValue(contentType));
    b.add(_u32(chunkSize));
    b.add(salt);
    b.add(baseNonce);
    b.addByte(kdfId);
    b.add(_u32(iterations));
    b.addByte(algoId);
    b.add(_u16(name.length));
    b.add(name);
    b.add(_u16(mime.length));
    b.add(mime);
    b.add(_u64(originalSize));
    return b.toBytes();
  }

                                                                        
                                                                          
                                                                            
  static (SaltyxHeader, int) fromBytes(Uint8List data) {
    var o = 0;
    void need(int n) {
      if (data.length < o + n) throw const FormatException('truncated header');
    }
    need(6);
    for (var i = 0; i < 6; i++) {
      if (data[o + i] != CryptoParams.magic[i]) {
        throw const FormatException('bad magic');
      }
    }
    o += 6;
    need(1 + 1 + 4);
    final version = data[o]; o += 1;
    final ctype = _ctypeFrom(data[o]); o += 1;
    final chunkSize = _readU32(data, o); o += 4;
    need(16 + 4);
    final salt = Uint8List.sublistView(data, o, o + 16); o += 16;
    final baseNonce = Uint8List.sublistView(data, o, o + 4); o += 4;
    need(1 + 4 + 1);
    final kdfId = data[o]; o += 1;
    final iterations = _readU32(data, o); o += 4;
    final algoId = data[o]; o += 1;
    need(2);
    final nameLen = _readU16(data, o); o += 2;
    need(nameLen);
    final name = utf8.decode(Uint8List.sublistView(data, o, o + nameLen)); o += nameLen;
    need(2);
    final mimeLen = _readU16(data, o); o += 2;
    need(mimeLen);
    final mime = utf8.decode(Uint8List.sublistView(data, o, o + mimeLen)); o += mimeLen;
    need(8);
    final origSize = _readU64(data, o); o += 8;
    return (
      SaltyxHeader(
        version: version,
        contentType: ctype,
        chunkSize: chunkSize,
        salt: Uint8List.fromList(salt),
        baseNonce: Uint8List.fromList(baseNonce),
        kdfId: kdfId,
        iterations: iterations,
        algoId: algoId,
        originalName: name,
        mimeType: mime,
        originalSize: origSize,
      ),
      o,
    );
  }

  static int _ctypeValue(SaltyxContentType t) => switch (t) {
        SaltyxContentType.image => CryptoParams.contentTypeImage,
        SaltyxContentType.video => CryptoParams.contentTypeVideo,
        SaltyxContentType.file => CryptoParams.contentTypeFile,
      };

  static SaltyxContentType _ctypeFrom(int v) => switch (v) {
        CryptoParams.contentTypeImage => SaltyxContentType.image,
        CryptoParams.contentTypeVideo => SaltyxContentType.video,
        CryptoParams.contentTypeFile => SaltyxContentType.file,
        _ => throw const FormatException('bad content type'),
      };

  static Uint8List _u16(int v) =>
      Uint8List.fromList([(v >> 8) & 0xFF, v & 0xFF]);
  static Uint8List _u32(int v) => Uint8List.fromList(
      [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF]);
  static Uint8List _u64(int v) => Uint8List.fromList([
      (v >> 56) & 0xFF, (v >> 48) & 0xFF, (v >> 40) & 0xFF, (v >> 32) & 0xFF,
      (v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF]);
  static int _readU16(List<int> d, int o) => (d[o] << 8) | d[o + 1];
  static int _readU32(List<int> d, int o) =>
      (d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3];
  static int _readU64(List<int> d, int o) {
    var v = 0;
    for (var i = 0; i < 8; i++) {
      v = (v << 8) | d[o + i];
    }
    return v;
  }
}
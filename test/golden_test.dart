@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:foggy/core/crypto/crypto_engine.dart';
import 'package:foggy/core/crypto/crypto_params.dart';
import 'package:foggy/core/crypto/saltyx_header.dart';

                                                                                
                                                                            
                                                                            
                                                                               
   
                                                        
void main() {
  const password = 'golden-key-for-foggy-v1';
  final expected = utf8.encode(
      'Foggy golden fixture v1 - \u0641\u0627\u06cc\u0644 \u0622\u0632\u0645\u0627\u06cc\u0634\u06cc\n');
  final fixture = File('test/fixtures/golden_v1.foggy');

  test('golden v1 header is parsed with the frozen layout', () {
    final bytes = fixture.readAsBytesSync();
    final (h, len) = SaltyxHeader.fromBytes(bytes);
    expect(h.version, 1);
    expect(h.contentType, SaltyxContentType.file);
    expect(h.chunkSize, CryptoParams.chunkSize);
    expect(h.iterations, 600000);
    expect(h.kdfId, CryptoParams.kdfIdPbkdf2Sha256);
    expect(h.algoId, CryptoParams.algoIdAes256Gcm);
    expect(h.originalName, 'golden.txt');
    expect(h.mimeType, 'text/plain');
    expect(h.originalSize, expected.length);
    expect(bytes.length, len + expected.length + CryptoParams.tagBytes);
  });

  test('golden v1 container still decrypts to the exact original bytes', () async {
    final tmp = await Directory.systemTemp.createTemp('foggy_golden');
    try {
      final out = await CryptoEngine.decryptFile(
        inputPath: fixture.path,
        outputDir: tmp.path,
        password: password,
      );
      expect(out.endsWith('golden.txt'), isTrue);
      expect(File(out).readAsBytesSync(), expected);
                                                              
      final names = tmp.listSync().map((e) => e.path.split(RegExp(r'[/\\]')).last);
      expect(names, ['golden.txt']);
    } finally {
      await tmp.delete(recursive: true);
    }
  });
}

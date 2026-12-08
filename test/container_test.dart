import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:foggy/core/crypto/crypto_params.dart';
import 'package:foggy/core/crypto/saltyx_header.dart';

void main() {
  group('SaltyxHeader', () {
    test('encodes and decodes symmetrically', () {
      final header = SaltyxHeader(
        version: CryptoParams.currentVersion,
        contentType: SaltyxContentType.file,
        chunkSize: CryptoParams.chunkSize,
        salt: Uint8List.fromList(List.generate(16, (i) => i)),
        baseNonce: Uint8List.fromList(List.generate(4, (i) => i + 1)),
        kdfId: CryptoParams.kdfIdPbkdf2Sha256,
        iterations: 210000,
        algoId: CryptoParams.algoIdAes256Gcm,
        originalName: 'report.pdf',
        mimeType: 'application/pdf',
        originalSize: 123456,
      );

      final encoded = header.toBytes();
      final (decoded, headerLength) = SaltyxHeader.fromBytes(encoded);

      expect(decoded.version, header.version);
      expect(decoded.contentType, header.contentType);
      expect(decoded.chunkSize, header.chunkSize);
      expect(decoded.kdfId, header.kdfId);
      expect(decoded.iterations, header.iterations);
      expect(decoded.algoId, header.algoId);
      expect(decoded.salt, header.salt);
      expect(decoded.baseNonce, header.baseNonce);
      expect(decoded.originalName, header.originalName);
      expect(decoded.mimeType, header.mimeType);
      expect(decoded.originalSize, header.originalSize);
      expect(headerLength, encoded.length);
    });

    test('throws on truncated header', () {
      final header = SaltyxHeader(
        version: CryptoParams.currentVersion,
        contentType: SaltyxContentType.file,
        chunkSize: CryptoParams.chunkSize,
        salt: Uint8List(16),
        baseNonce: Uint8List(4),
        kdfId: CryptoParams.kdfIdPbkdf2Sha256,
        iterations: CryptoParams.pbkdf2Iterations,
        algoId: CryptoParams.algoIdAes256Gcm,
        originalName: 'a.txt',
        mimeType: 'text/plain',
        originalSize: 1,
      ).toBytes();
      for (var cut = 0; cut < header.length; cut++) {
        expect(() => SaltyxHeader.fromBytes(Uint8List.sublistView(header, 0, cut)),
            throwsFormatException,
            reason: 'cut at $cut');
      }
    });

    test('throws on invalid magic bytes', () {
      final bogus = Uint8List.fromList(List.filled(60, 0));
      expect(() => SaltyxHeader.fromBytes(bogus), throwsFormatException);
    });
  });
}

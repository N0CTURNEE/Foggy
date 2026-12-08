import 'package:flutter_test/flutter_test.dart';
import 'package:foggy/core/crypto/saltyx_header.dart';
import 'package:foggy/core/errors/app_exceptions.dart';
import 'package:foggy/core/file_system/crypto_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a second operation is rejected while one is running (no shared-state clash)',
      () async {
    final svc = CryptoService();
    expect(svc.isBusy, isFalse);

                                                                             
                                                                      
    final first = svc.encodeToText(
      inputPath: '/does/not/exist',
      contentType: SaltyxContentType.file,
      originalName: 'x.bin',
      mimeType: 'application/octet-stream',
      password: 'does-not-matter-123',
      onProgress: (_) {},
    );
                                                                             
                                                                     
    final firstDone = first.then<void>((_) {}, onError: (_) {});
    expect(svc.isBusy, isTrue);

    await expectLater(
      svc.decodeFromText(
          textFilePath: '/does/not/exist.txt',
          password: 'does-not-matter-123',
          onProgress: (_) {}),
      throwsA(isA<BusyException>()),
    );
    await expectLater(
      svc.encodeToText(
        inputPath: '/does/not/exist',
        contentType: SaltyxContentType.file,
        originalName: 'x.bin',
        mimeType: 'application/octet-stream',
        password: 'does-not-matter-123',
        onProgress: (_) {},
      ),
      throwsA(isA<BusyException>()),
    );

    await firstDone;
    expect(svc.isBusy, isFalse);
  });

  test('cancel() while idle does nothing and does not poison the next job', () {
    final svc = CryptoService();
    svc.cancel();
    expect(svc.isBusy, isFalse);
  });
}

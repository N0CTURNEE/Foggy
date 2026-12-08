import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:foggy/core/crypto/crypto_engine.dart';
import 'package:foggy/core/crypto/saltyx_header.dart';
import 'package:foggy/core/errors/app_exceptions.dart';
import 'package:foggy/core/file_system/text_codec.dart';

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('fg_text'));
  tearDown(() async => tmp.delete(recursive: true));

  Uint8List randomBlob(int n, [int seed = 7]) {
    final r = Random(seed);
    return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
  }

                                                                   
  Future<String> encodeBytes(Uint8List data) async {
    await File('${tmp.path}/c.bin').writeAsBytes(data);
    final textPath = '${tmp.path}/t.txt';
    await TextCodec.containerToTextFile('${tmp.path}/c.bin', textPath);
    return textPath;
  }

  Future<Uint8List> decodeText(String textPath) async {
    final out = '${tmp.path}/o.bin';
    await TextCodec.textFileToContainerFile(textPath, out);
    return File(out).readAsBytes();
  }

  group('text codec roundtrip', () {
    for (final n in [0, 1, 2, 3, 4, 100, 3 * 256 * 1024 - 1, 3 * 256 * 1024,
        3 * 256 * 1024 + 1, 5 * 1024 * 1024 + 123]) {
      test('$n bytes', () async {
        final data = randomBlob(n);
        final text = await encodeBytes(data);
        expect(await File(text).readAsString(), startsWith(TextCodec.prefix));
        expect(await decodeText(text), data);
      });
    }

    test('real encrypted container survives text roundtrip and decrypts', () async {
      final src = File('${tmp.path}/pic.jpg');
      final data = Uint8List.fromList(
          List.generate(5 * 1024 * 1024 + 123, (i) => (i * 31) & 0xFF));
      await src.writeAsBytes(data);
      final container = await CryptoEngine.encryptFile(
          inputPath: src.path,
          outputPath: '${tmp.path}/c.foggy',
          password: 'key-123456789',
          contentType: SaltyxContentType.image,
          originalName: 'pic.jpg',
          mimeType: 'image/jpeg');
      final textPath = '${tmp.path}/t.txt';
      await TextCodec.containerToTextFile(container, textPath);
      await TextCodec.textFileToContainerFile(textPath, '${tmp.path}/c3.foggy');
      expect(await File('${tmp.path}/c3.foggy').readAsBytes(),
          await File(container).readAsBytes());
      final out = await CryptoEngine.decryptFile(
          inputPath: '${tmp.path}/c3.foggy',
          outputDir: tmp.path,
          password: 'key-123456789');
      expect(await File(out).readAsBytes(), data);
    });
  });

  group('tolerant decoding (messenger / editor artefacts)', () {
    final data = randomBlob(10000);

    Future<String> textOf() async => File(await encodeBytes(data)).readAsString();

    Future<Uint8List> decodeBytes(List<int> fileBytes) async {
      final p = '${tmp.path}/in.txt';
      await File(p).writeAsBytes(fileBytes);
      return decodeText(p);
    }

    test('76-column CRLF line wrapping', () async {
      final t = await textOf();
      final wrapped = RegExp('.{1,76}').allMatches(t).map((m) => m[0]).join('\r\n');
      expect(await decodeBytes(utf8.encode(wrapped)), data);
    });

    test('spaces, tabs and NBSP inside the text', () async {
      final t = await textOf();
      final noisy = t.replaceAllMapped(RegExp('.{40}'), (m) => '${m[0]} \t\u00A0');
      expect(await decodeBytes(utf8.encode(noisy)), data);
    });

    test('RLM / LRM / ZWNJ / ZWSP / soft hyphen inserted by messengers', () async {
      final t = await textOf();
      final noisy = '\u200F${t.replaceAllMapped(RegExp('.{30}'), (m) => '${m[0]}\u200E\u200C\u200B\u00AD\u200F')}';
      expect(await decodeBytes(utf8.encode(noisy)), data);
    });

    test('UTF-8 BOM', () async {
      final t = await textOf();
      expect(await decodeBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(t)]), data);
    });

    test('UTF-16 LE with BOM', () async {
      final t = await textOf();
      final bytes = <int>[0xFF, 0xFE];
      for (final c in t.codeUnits) {
        bytes..add(c & 0xFF)..add(c >> 8);
      }
      expect(await decodeBytes(bytes), data);
    });

    test('legacy SLTX1 prefix is still accepted', () async {
      final t = await textOf();
      final legacy = t.replaceFirst(TextCodec.prefix, 'SLTX1:');
      expect(await decodeBytes(utf8.encode(legacy)), data);
    });

    test('text without a prefix is accepted', () async {
      final t = await textOf();
      expect(await decodeBytes(utf8.encode(t.substring(TextCodec.prefix.length))), data);
    });

    test('invalid Base64 (bad padding in the middle) is rejected cleanly', () async {
      final p = '${tmp.path}/bad.txt';
      await File(p).writeAsString('FOGGY1:QUJD=REVG');
      await expectLater(
        TextCodec.textFileToContainerFile(p, '${tmp.path}/bad.foggy'),
        throwsA(isA<InvalidContainerException>()),
      );
      expect(File('${tmp.path}/bad.foggy').existsSync(), isFalse);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:foggy/core/crypto/saltyx_header.dart';

void main() {
  test('SaltyxContentType has expected values', () {
    expect(SaltyxContentType.values.map((e) => e.name),
        containsAll(['image', 'video', 'file']));
  });
}

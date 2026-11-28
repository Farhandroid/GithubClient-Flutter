import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every ARB key has a non-empty description', () {
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, Object?>;
    final messageKeys = arb.keys.where((key) => !key.startsWith('@'));

    for (final key in messageKeys) {
      final metadata = arb['@$key'];
      expect(metadata, isA<Map<String, Object?>>(), reason: key);

      final description = (metadata! as Map<String, Object?>)['description'];
      expect(description, isA<String>(), reason: key);
      expect((description! as String).isNotEmpty, isTrue, reason: key);
    }
  });
}

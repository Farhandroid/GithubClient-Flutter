import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/format/compact_count.dart';

void main() {
  test('compacts thousands and millions', () {
    expect(compactCount(999), '999');
    expect(compactCount(1000), '1k');
    expect(compactCount(1200), '1.2k');
    expect(compactCount(1999), '1.9k');
    expect(compactCount(1000000), '1m');
    expect(compactCount(-1200), '-1.2k');
  });
}

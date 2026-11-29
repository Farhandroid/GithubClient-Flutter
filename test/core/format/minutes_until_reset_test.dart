import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/format/minutes_until_reset.dart';

void main() {
  final now = DateTime.utc(2026, 6, 15, 12);

  test('truncates to whole minutes and never reports zero', () {
    expect(minutesUntilReset(now.add(const Duration(minutes: 30)), now), 30);
    expect(minutesUntilReset(now.add(const Duration(seconds: 90)), now), 1);
    expect(minutesUntilReset(now, now), 1);
    expect(minutesUntilReset(now.subtract(const Duration(minutes: 5)), now), 1);
  });
}

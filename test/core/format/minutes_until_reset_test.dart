import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/format/minutes_until_reset.dart';

void main() {
  final now = DateTime.utc(2026, 6, 15, 12);

  test('rounds up and reports zero after the reset', () {
    expect(minutesUntilReset(now.add(const Duration(minutes: 30)), now), 30);
    expect(minutesUntilReset(now.add(const Duration(seconds: 90)), now), 2);
    expect(minutesUntilReset(now.add(const Duration(seconds: 1)), now), 1);
    expect(minutesUntilReset(now, now), 0);
    expect(minutesUntilReset(now.subtract(const Duration(minutes: 5)), now), 0);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/no_retry.dart';

void main() {
  test('never schedules a retry', () {
    expect(noRetry(0, Exception('offline')), isNull);
    expect(noRetry(4, 'failed'), isNull);
  });
}

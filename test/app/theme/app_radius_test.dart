import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';

void main() {
  test('radius tokens match the design system', () {
    expect(AppRadius.xs, 4);
    expect(AppRadius.sm, 8);
    expect(AppRadius.md, 12);
    expect(AppRadius.lg, 16);
    expect(AppRadius.full, 9999);
  });
}

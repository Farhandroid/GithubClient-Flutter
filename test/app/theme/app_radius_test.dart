import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';

void main() {
  test('radius tokens match the design system', () {
    expect(AppRadius.xs, 6);
    expect(AppRadius.sm, 12);
    expect(AppRadius.md, 16);
    expect(AppRadius.lg, 24);
    expect(AppRadius.xl, 32);
    expect(AppRadius.full, 9999);
  });
}

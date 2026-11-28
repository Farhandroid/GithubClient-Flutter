import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';

void main() {
  test('spacing tokens match the design system', () {
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 12);
    expect(AppSpacing.lg, 16);
    expect(AppSpacing.xl, 24);
    expect(AppSpacing.xxl, 32);
  });
}

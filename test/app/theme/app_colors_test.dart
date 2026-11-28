import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light accent colors match the design system', () {
    expect(AppColors.light.accent, const Color(0xFF8A5300));
    expect(AppColors.light.accentContainer, const Color(0xFFFFDCB2));
    expect(AppColors.light.onAccentContainer, const Color(0xFF2C1700));
  });

  test('dark accent colors match the design system', () {
    expect(AppColors.dark.accent, const Color(0xFFFFB951));
    expect(AppColors.dark.accentContainer, const Color(0xFF693C00));
    expect(AppColors.dark.onAccentContainer, const Color(0xFFFFDDB3));
  });

  test('copyWith replaces only the given colors', () {
    const replacement = Color(0xFF000000);
    final copied = AppColors.light.copyWith(accent: replacement);

    expect(copied.accent, replacement);
    expect(copied.accentContainer, AppColors.light.accentContainer);
    expect(copied.onAccentContainer, AppColors.light.onAccentContainer);
  });

  test('lerp blends each color', () {
    final blended = AppColors.light.lerp(AppColors.dark, 0.5);

    expect(
      blended.accent,
      Color.lerp(AppColors.light.accent, AppColors.dark.accent, 0.5),
    );
    expect(
      blended.accentContainer,
      Color.lerp(
        AppColors.light.accentContainer,
        AppColors.dark.accentContainer,
        0.5,
      ),
    );
    expect(
      blended.onAccentContainer,
      Color.lerp(
        AppColors.light.onAccentContainer,
        AppColors.dark.onAccentContainer,
        0.5,
      ),
    );
  });
}

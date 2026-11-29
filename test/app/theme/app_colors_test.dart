import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('day colors match the design system', () {
    expect(AppColors.light.star, const Color(0xFFA34A08));
    expect(AppColors.light.backdropTint, const Color(0xFFD7EFEA));
    expect(AppColors.light.cardShadow, const Color(0x0F143246));
  });

  test('night colors match the design system', () {
    expect(AppColors.dark.star, const Color(0xFFFBBF24));
    expect(AppColors.dark.backdropTint, const Color(0x1F5EEAD4));
    expect(AppColors.dark.cardShadow, const Color(0x52000000));
  });

  test('copyWith replaces only the given colors', () {
    const replacement = Color(0xFF000000);
    final copied = AppColors.light.copyWith(star: replacement);

    expect(copied.star, replacement);
    expect(copied.backdropTint, AppColors.light.backdropTint);
    expect(copied.cardShadow, AppColors.light.cardShadow);
  });

  test('copyWith with no arguments keeps every color', () {
    final copied = AppColors.dark.copyWith();

    expect(copied.star, AppColors.dark.star);
    expect(copied.backdropTint, AppColors.dark.backdropTint);
    expect(copied.cardShadow, AppColors.dark.cardShadow);
  });

  test('lerp blends each color', () {
    const light = AppColors.light;
    const dark = AppColors.dark;
    final blended = light.lerp(dark, 0.5);

    expect(blended.star, Color.lerp(light.star, dark.star, 0.5));
    expect(
      blended.backdropTint,
      Color.lerp(light.backdropTint, dark.backdropTint, 0.5),
    );
    expect(
      blended.cardShadow,
      Color.lerp(light.cardShadow, dark.cardShadow, 0.5),
    );
  });

  test('lerp with another extension type keeps this one', () {
    expect(AppColors.light.lerp(null, 0.5), same(AppColors.light));
  });
}

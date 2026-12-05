import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, scheme) in [
    ('day', lightColorScheme),
    ('night', darkColorScheme),
  ]) {
    test('$name mono styles match the design system', () {
      final styles = AppTextStyles.fromColorScheme(scheme);

      _expectMono(styles.monoSmall, 13, 18, FontWeight.w400);
      expect(styles.monoSmall.color, scheme.onSurfaceVariant);

      _expectMono(styles.monoLabel, 13, 16, FontWeight.w600);
      expect(styles.monoLabel.color, scheme.onSurface);

      _expectMono(styles.statValue, 28, 32, FontWeight.w600);
      expect(styles.statValue.color, scheme.onSurface);
      expect(styles.statValue.letterSpacing, -1);
    });
  }

  test('bold text makes every mono style one weight step heavier', () {
    final regular = AppTextStyles.fromColorScheme(lightColorScheme);
    final bold = AppTextStyles.fromColorScheme(
      lightColorScheme,
      isBoldText: true,
    );

    for (final (from, to) in [
      (regular.monoSmall, bold.monoSmall),
      (regular.monoLabel, bold.monoLabel),
      (regular.statValue, bold.statValue),
    ]) {
      final weight = AppFonts.boldTextWeight(from.fontWeight!);
      expect(to.fontWeight, weight);
      expect(to.fontVariations, AppFonts.weight(weight));
      expect(to.fontSize, from.fontSize);
      expect(to.color, from.color);
    }
  });

  test('copyWith replaces only the given style', () {
    final styles = AppTextStyles.fromColorScheme(lightColorScheme);
    const replacement = TextStyle(fontSize: 1);
    final copied = styles.copyWith(monoLabel: replacement);

    expect(copied.monoLabel, replacement);
    expect(copied.monoSmall, styles.monoSmall);
    expect(copied.statValue, styles.statValue);
    expect(styles.copyWith().statValue, styles.statValue);
  });

  test('lerp blends each style and ignores other extension types', () {
    final day = AppTextStyles.fromColorScheme(lightColorScheme);
    final night = AppTextStyles.fromColorScheme(darkColorScheme);
    final blended = day.lerp(night, 1);

    expect(blended.monoSmall.color, night.monoSmall.color);
    expect(blended.monoLabel.color, night.monoLabel.color);
    expect(blended.statValue.color, night.statValue.color);
    expect(day.lerp(null, 0.5), same(day));
  });
}

void _expectMono(
  TextStyle style,
  double size,
  double lineHeight,
  FontWeight weight,
) {
  expect(style.fontFamily, AppFonts.mono);
  expect(style.fontFamilyFallback, AppFonts.monoFallback);
  expect(style.fontSize, size);
  expect(style.height, lineHeight / size);
  expect(style.fontWeight, weight);
  expect(style.fontVariations, AppFonts.weight(weight));
}

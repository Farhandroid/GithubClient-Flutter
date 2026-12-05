import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:github_client_flutter/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('text styles match the design system', () {
    final theme = AppTypography.textTheme;
    final expected = <String, (TextStyle?, double, double, FontWeight)>{
      'headlineMedium': (theme.headlineMedium, 28, 36, FontWeight.w600),
      'titleLarge': (theme.titleLarge, 20, 28, FontWeight.w600),
      'titleMedium': (theme.titleMedium, 17, 24, FontWeight.w600),
      'titleSmall': (theme.titleSmall, 15, 20, FontWeight.w600),
      'bodyLarge': (theme.bodyLarge, 15, 24, FontWeight.w400),
      'bodyMedium': (theme.bodyMedium, 15, 20, FontWeight.w400),
      'bodySmall': (theme.bodySmall, 13, 16, FontWeight.w400),
      'labelLarge': (theme.labelLarge, 15, 20, FontWeight.w600),
      'labelMedium': (theme.labelMedium, 13, 16, FontWeight.w600),
      'labelSmall': (theme.labelSmall, 12, 16, FontWeight.w600),
    };

    for (final MapEntry(key: name, value: (style, size, line, weight))
        in expected.entries) {
      expect(style?.fontSize, size, reason: name);
      expect(style?.height, line / size, reason: name);
      expect(style?.fontWeight, weight, reason: name);
      expect(style?.fontVariations, AppFonts.weight(weight), reason: name);
    }
    expect(theme.headlineMedium?.letterSpacing, -0.5);
  });

  test('the bold text theme is one weight step heavier', () {
    final regular = AppTypography.textTheme;
    final bold = AppTypography.boldTextTheme;
    final pairs = <String, (TextStyle?, TextStyle?)>{
      'headlineMedium': (regular.headlineMedium, bold.headlineMedium),
      'titleLarge': (regular.titleLarge, bold.titleLarge),
      'titleMedium': (regular.titleMedium, bold.titleMedium),
      'titleSmall': (regular.titleSmall, bold.titleSmall),
      'bodyLarge': (regular.bodyLarge, bold.bodyLarge),
      'bodyMedium': (regular.bodyMedium, bold.bodyMedium),
      'bodySmall': (regular.bodySmall, bold.bodySmall),
      'labelLarge': (regular.labelLarge, bold.labelLarge),
      'labelMedium': (regular.labelMedium, bold.labelMedium),
      'labelSmall': (regular.labelSmall, bold.labelSmall),
    };

    for (final MapEntry(key: name, value: (from, to)) in pairs.entries) {
      final weight = AppFonts.boldTextWeight(from!.fontWeight!);
      expect(to?.fontWeight, weight, reason: name);
      expect(to?.fontVariations, AppFonts.weight(weight), reason: name);
      expect(to?.fontSize, from.fontSize, reason: name);
      expect(to?.height, from.height, reason: name);
      expect(to?.letterSpacing, from.letterSpacing, reason: name);
    }
  });
}

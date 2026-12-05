import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static final TextTheme textTheme = TextTheme(
    headlineMedium: _style(
      size: 28,
      lineHeight: 36,
      weight: FontWeight.w600,
      letterSpacing: -0.5,
    ),
    titleLarge: _style(size: 20, lineHeight: 28, weight: FontWeight.w600),
    titleMedium: _style(size: 17, lineHeight: 24, weight: FontWeight.w600),
    titleSmall: _style(size: 15, lineHeight: 20, weight: FontWeight.w600),
    bodyLarge: _style(size: 15, lineHeight: 24, weight: FontWeight.w400),
    bodyMedium: _style(size: 15, lineHeight: 20, weight: FontWeight.w400),
    bodySmall: _style(size: 13, lineHeight: 16, weight: FontWeight.w400),
    labelLarge: _style(size: 15, lineHeight: 20, weight: FontWeight.w600),
    labelMedium: _style(size: 13, lineHeight: 16, weight: FontWeight.w600),
    labelSmall: _style(size: 12, lineHeight: 16, weight: FontWeight.w600),
  );

  /// [textTheme] one weight step heavier, for Bold Text.
  static final TextTheme boldTextTheme = TextTheme(
    headlineMedium: AppFonts.withBoldText(textTheme.headlineMedium!),
    titleLarge: AppFonts.withBoldText(textTheme.titleLarge!),
    titleMedium: AppFonts.withBoldText(textTheme.titleMedium!),
    titleSmall: AppFonts.withBoldText(textTheme.titleSmall!),
    bodyLarge: AppFonts.withBoldText(textTheme.bodyLarge!),
    bodyMedium: AppFonts.withBoldText(textTheme.bodyMedium!),
    bodySmall: AppFonts.withBoldText(textTheme.bodySmall!),
    labelLarge: AppFonts.withBoldText(textTheme.labelLarge!),
    labelMedium: AppFonts.withBoldText(textTheme.labelMedium!),
    labelSmall: AppFonts.withBoldText(textTheme.labelSmall!),
  );

  static TextStyle _style({
    required double size,
    required double lineHeight,
    required FontWeight weight,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontSize: size,
      fontVariations: AppFonts.weight(weight),
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
    );
  }
}

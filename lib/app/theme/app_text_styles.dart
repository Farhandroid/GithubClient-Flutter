import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:material_ui/material_ui.dart';

final class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const new({
    required this.monoSmall,
    required this.monoLabel,
    required this.statValue,
  });

  /// With [isBoldText] every style is one weight step heavier.
  factory fromColorScheme(ColorScheme scheme, {bool isBoldText = false}) {
    final styles = AppTextStyles(
      monoSmall: _mono(
        size: 13,
        lineHeight: 18,
        weight: FontWeight.w400,
        color: scheme.onSurfaceVariant,
      ),
      monoLabel: _mono(
        size: 13,
        lineHeight: 16,
        weight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      statValue: _mono(
        size: 28,
        lineHeight: 32,
        weight: FontWeight.w600,
        color: scheme.onSurface,
        letterSpacing: -1,
      ),
    );
    if (!isBoldText) {
      return styles;
    }
    return styles.copyWith(
      monoSmall: AppFonts.withBoldText(styles.monoSmall),
      monoLabel: AppFonts.withBoldText(styles.monoLabel),
      statValue: AppFonts.withBoldText(styles.statValue),
    );
  }

  /// `@login` and `owner/repo`.
  final TextStyle monoSmall;

  /// Small counts next to an icon, such as stars.
  final TextStyle monoLabel;

  /// Large profile numbers: followers, following, repositories.
  final TextStyle statValue;

  static TextStyle _mono({
    required double size,
    required double lineHeight,
    required FontWeight weight,
    required Color color,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      color: color,
      fontFamily: AppFonts.mono,
      fontFamilyFallback: AppFonts.monoFallback,
      fontSize: size,
      fontVariations: AppFonts.weight(weight),
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
    );
  }

  @override
  AppTextStyles copyWith({
    TextStyle? monoSmall,
    TextStyle? monoLabel,
    TextStyle? statValue,
  }) {
    return AppTextStyles(
      monoSmall: monoSmall ?? this.monoSmall,
      monoLabel: monoLabel ?? this.monoLabel,
      statValue: statValue ?? this.statValue,
    );
  }

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) {
      return this;
    }

    return AppTextStyles(
      monoSmall: TextStyle.lerp(monoSmall, other.monoSmall, t)!,
      monoLabel: TextStyle.lerp(monoLabel, other.monoLabel, t)!,
      statValue: TextStyle.lerp(statValue, other.statValue, t)!,
    );
  }
}

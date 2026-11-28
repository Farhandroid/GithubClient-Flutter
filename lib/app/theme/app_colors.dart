import 'package:material_ui/material_ui.dart';

final class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.accent,
    required this.accentContainer,
    required this.onAccentContainer,
  });

  static const light = AppColors(
    accent: Color(0xFF8A5300),
    accentContainer: Color(0xFFFFDCB2),
    onAccentContainer: Color(0xFF2C1700),
  );

  static const dark = AppColors(
    accent: Color(0xFFFFB951),
    accentContainer: Color(0xFF693C00),
    onAccentContainer: Color(0xFFFFDDB3),
  );

  final Color accent;
  final Color accentContainer;
  final Color onAccentContainer;

  @override
  AppColors copyWith({
    Color? accent,
    Color? accentContainer,
    Color? onAccentContainer,
  }) {
    return AppColors(
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }

    return AppColors(
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      onAccentContainer: Color.lerp(
        onAccentContainer,
        other.onAccentContainer,
        t,
      )!,
    );
  }
}

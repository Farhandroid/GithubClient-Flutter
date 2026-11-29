import 'package:material_ui/material_ui.dart';

final class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.star,
    required this.backdropTint,
    required this.cardShadow,
  });

  static const light = AppColors(
    star: Color(0xFFA34A08),
    backdropTint: Color(0xFFD7EFEA),
    cardShadow: Color(0x0F143246),
  );

  static const dark = AppColors(
    star: Color(0xFFFBBF24),
    backdropTint: Color(0x1F5EEAD4),
    cardShadow: Color(0x52000000),
  );

  final Color star;

  /// Day: the top color of the teal wash. Night: the mint glow color.
  final Color backdropTint;

  final Color cardShadow;

  @override
  AppColors copyWith({Color? star, Color? backdropTint, Color? cardShadow}) {
    return AppColors(
      star: star ?? this.star,
      backdropTint: backdropTint ?? this.backdropTint,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }

    return AppColors(
      star: Color.lerp(star, other.star, t)!,
      backdropTint: Color.lerp(backdropTint, other.backdropTint, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}

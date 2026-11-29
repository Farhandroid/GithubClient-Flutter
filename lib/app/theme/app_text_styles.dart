import 'package:material_ui/material_ui.dart';

final class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const new({required this.monoSmall});

  factory fromColorScheme(ColorScheme scheme) {
    return AppTextStyles(
      monoSmall: TextStyle(
        color: scheme.onSurfaceVariant,
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Menlo', 'Courier'],
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 18 / 13,
      ),
    );
  }

  final TextStyle monoSmall;

  @override
  AppTextStyles copyWith({TextStyle? monoSmall}) {
    return AppTextStyles(monoSmall: monoSmall ?? this.monoSmall);
  }

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) {
      return this;
    }

    return AppTextStyles(
      monoSmall: TextStyle.lerp(monoSmall, other.monoSmall, t)!,
    );
  }
}

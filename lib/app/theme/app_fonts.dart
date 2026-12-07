import 'package:material_ui/material_ui.dart';

abstract final class AppFonts {
  static const String sans = 'Plus Jakarta Sans';
  static const String mono = 'JetBrains Mono';
  static const List<String> monoFallback = ['Menlo', 'Roboto Mono'];

  /// Both fonts ship as one variable file, so the weight must also drive the
  /// `wght` axis; [FontWeight] alone only picks the registered face.
  static List<FontVariation> weight(FontWeight weight) {
    return [FontVariation.weight(weight.value.toDouble())];
  }

  /// The weight to draw [weight] at when the user turns on Bold Text (iOS)
  /// or font weight adjustment (Android): 400 → 600 and 600 → 700.
  static FontWeight boldTextWeight(FontWeight weight) {
    return switch (weight) {
      FontWeight.w400 => FontWeight.w600,
      FontWeight.w600 => FontWeight.w700,
      _ => weight,
    };
  }

  /// [style] drawn one weight step heavier, for Bold Text.
  static TextStyle withBoldText(TextStyle style) {
    final bold = boldTextWeight(style.fontWeight ?? FontWeight.w400);
    return style.copyWith(fontVariations: weight(bold), fontWeight: bold);
  }
}

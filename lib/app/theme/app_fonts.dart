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
}

import 'package:material_ui/material_ui.dart';

abstract final class AppShadows {
  static const double cardBlur = 24;
  static const Offset cardOffset = Offset(0, 8);

  static List<BoxShadow> card(Color color) {
    return [BoxShadow(blurRadius: cardBlur, color: color, offset: cardOffset)];
  }
}

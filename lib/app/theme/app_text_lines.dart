import 'package:material_ui/material_ui.dart';

/// How many lines text may take before it is cut, by text size.
///
/// At large text sizes cutting text hides most of it, so names wrap and
/// long text is shown in full.
abstract final class AppTextLines {
  /// Above this text scale, text counts as large.
  static const double largeTextScale = 1.3;

  /// Android scales small text more than large text, so the scale is read
  /// at the body text size.
  static const double _referenceFontSize = 15;

  static bool isLargeText(TextScaler textScaler) {
    final scale = textScaler.scale(_referenceFontSize) / _referenceFontSize;
    return scale > largeTextScale;
  }

  /// Logins, profile names and repository names.
  static int name(TextScaler textScaler) => isLargeText(textScaler) ? 2 : 1;

  /// Bios and repository descriptions. Null means no limit.
  static int? longText(TextScaler textScaler) {
    return isLargeText(textScaler) ? null : 3;
  }

  /// The overflow to pair with [longText]. An ellipsis without a line limit
  /// cuts text after its first line, so unlimited text has none.
  static TextOverflow? longTextOverflow(TextScaler textScaler) {
    return isLargeText(textScaler) ? null : TextOverflow.ellipsis;
  }
}

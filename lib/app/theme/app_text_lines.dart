import 'package:material_ui/material_ui.dart';

/// How many lines text may take before it is cut, and when rows stack, by
/// text size.
///
/// At large text sizes cutting text hides most of it, so names wrap and
/// long text is shown in full. Above [stackedLayoutTextScale] rows stack
/// their parts so text gets the full width, and names are never cut.
abstract final class AppTextLines {
  /// Above this text scale, text counts as large.
  static const double largeTextScale = 1.3;

  /// Above this text scale, rows stack and names have no line limit.
  static const double stackedLayoutTextScale = 2;

  /// Android scales small text more than large text, so the scale is read
  /// at the body text size.
  static const double _referenceFontSize = 15;

  static double _scale(TextScaler textScaler) {
    return textScaler.scale(_referenceFontSize) / _referenceFontSize;
  }

  static bool isLargeText(TextScaler textScaler) {
    return _scale(textScaler) > largeTextScale;
  }

  /// Whether rows put their avatar, stars and arrow above or below the text
  /// instead of beside it.
  static bool isStackedLayout(TextScaler textScaler) {
    return _scale(textScaler) > stackedLayoutTextScale;
  }

  /// Logins, profile names and repository names. Null means no limit.
  static int? name(TextScaler textScaler) {
    if (isStackedLayout(textScaler)) {
      return null;
    }
    return isLargeText(textScaler) ? 2 : 1;
  }

  /// The overflow to pair with [name].
  static TextOverflow? nameOverflow(TextScaler textScaler) {
    return isStackedLayout(textScaler) ? null : TextOverflow.ellipsis;
  }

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

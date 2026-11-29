import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('text pairs meet the contrast minimum in both themes', () {
    final pairs = <(ColorScheme, AppColors)>[
      (lightColorScheme, AppColors.light),
      (darkColorScheme, AppColors.dark),
    ];

    for (final (scheme, colors) in pairs) {
      expect(
        _contrast(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.onSurfaceVariant, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.primary, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.accent, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.outline, scheme.surface),
        greaterThanOrEqualTo(3),
      );
    }
  });
}

double _contrast(Color foreground, Color background) {
  final lighter = math.max(
    foreground.computeLuminance(),
    background.computeLuminance(),
  );
  final darker = math.min(
    foreground.computeLuminance(),
    background.computeLuminance(),
  );
  return (lighter + 0.05) / (darker + 0.05);
}

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, scheme, colors) in [
    ('day', lightColorScheme, AppColors.light),
    ('night', darkColorScheme, AppColors.dark),
  ]) {
    test('$name text and icons meet the contrast minimum', () {
      final backdropTop = Color.alphaBlend(colors.backdropTint, scheme.surface);
      final grounds = {
        'surface': scheme.surface,
        'card': scheme.surfaceContainerLow,
        'high': scheme.surfaceContainerHigh,
        'backdrop': backdropTop,
      };

      for (final MapEntry(key: ground, value: background) in grounds.entries) {
        for (final (role, foreground) in [
          ('onSurface', scheme.onSurface),
          ('onSurfaceVariant', scheme.onSurfaceVariant),
          ('primary', scheme.primary),
        ]) {
          expect(
            _contrast(foreground, background),
            greaterThanOrEqualTo(4.5),
            reason: '$role on $ground',
          );
        }
        expect(
          _contrast(colors.star, background),
          greaterThanOrEqualTo(3),
          reason: 'star on $ground',
        );
      }

      expect(_contrast(scheme.onPrimary, scheme.primary), greaterThan(4.5));
      expect(
        _contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.onErrorContainer, scheme.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.error, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(scheme.outline, scheme.surface),
        greaterThanOrEqualTo(3),
      );
    });
  }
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

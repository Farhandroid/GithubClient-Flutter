import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('day color scheme roles match the design system', () {
    expect(lightColorScheme.brightness, Brightness.light);
    _expectRoles(lightColorScheme, const {
      'primary': 0xFF0B6B63,
      'onPrimary': 0xFFFFFFFF,
      'primaryContainer': 0xFFDDF0EC,
      'onPrimaryContainer': 0xFF0B4F4A,
      'surface': 0xFFF4F6F9,
      'surfaceContainerLowest': 0xFFFFFFFF,
      'surfaceContainerLow': 0xFFFFFFFF,
      'surfaceContainer': 0xFFEDF0F4,
      'surfaceContainerHigh': 0xFFE4E8EE,
      'surfaceContainerHighest': 0xFFD9DFE7,
      'onSurface': 0xFF0F141C,
      'onSurfaceVariant': 0xFF5A616B,
      'outline': 0xFF7A8391,
      'outlineVariant': 0xFFE3E7EC,
      'error': 0xFFBA1A1A,
      'onError': 0xFFFFFFFF,
      'errorContainer': 0xFFFFDAD6,
      'onErrorContainer': 0xFF410002,
    });
  });

  test('night color scheme roles match the design system', () {
    expect(darkColorScheme.brightness, Brightness.dark);
    _expectRoles(darkColorScheme, const {
      'primary': 0xFF5EEAD4,
      'onPrimary': 0xFF04201C,
      'primaryContainer': 0xFF1B2F34,
      'onPrimaryContainer': 0xFF5EEAD4,
      'surface': 0xFF0B0F14,
      'surfaceContainerLowest': 0xFF080B0F,
      'surfaceContainerLow': 0xFF141A22,
      'surfaceContainer': 0xFF1A222C,
      'surfaceContainerHigh': 0xFF1E2733,
      'surfaceContainerHighest': 0xFF263140,
      'onSurface': 0xFFF2F4F8,
      'onSurfaceVariant': 0xFFA0A9B5,
      'outline': 0xFF6B7889,
      'outlineVariant': 0xFF1E2733,
      'error': 0xFFFFB4AB,
      'onError': 0xFF690005,
      'errorContainer': 0xFF93000A,
      'onErrorContainer': 0xFFFFDAD6,
    });
  });
}

void _expectRoles(ColorScheme scheme, Map<String, int> expected) {
  final actual = <String, Color>{
    'primary': scheme.primary,
    'onPrimary': scheme.onPrimary,
    'primaryContainer': scheme.primaryContainer,
    'onPrimaryContainer': scheme.onPrimaryContainer,
    'surface': scheme.surface,
    'surfaceContainerLowest': scheme.surfaceContainerLowest,
    'surfaceContainerLow': scheme.surfaceContainerLow,
    'surfaceContainer': scheme.surfaceContainer,
    'surfaceContainerHigh': scheme.surfaceContainerHigh,
    'surfaceContainerHighest': scheme.surfaceContainerHighest,
    'onSurface': scheme.onSurface,
    'onSurfaceVariant': scheme.onSurfaceVariant,
    'outline': scheme.outline,
    'outlineVariant': scheme.outlineVariant,
    'error': scheme.error,
    'onError': scheme.onError,
    'errorContainer': scheme.errorContainer,
    'onErrorContainer': scheme.onErrorContainer,
  };
  for (final MapEntry(key: role, value: hex) in expected.entries) {
    expect(actual[role], Color(hex), reason: role);
  }
}

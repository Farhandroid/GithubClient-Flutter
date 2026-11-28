import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light color scheme roles match the design system', () {
    expect(lightColorScheme.brightness, Brightness.light);
    _expectRoles(
      lightColorScheme,
      primary: 0xFF0B6E69,
      onPrimary: 0xFFFFFFFF,
      primaryContainer: 0xFFC4ECE8,
      onPrimaryContainer: 0xFF00332F,
      surface: 0xFFF7F9F9,
      surfaceContainer: 0xFFEEF2F2,
      surfaceContainerHigh: 0xFFE4EAEA,
      onSurface: 0xFF161D1D,
      onSurfaceVariant: 0xFF45524F,
      outline: 0xFF6F7B79,
      outlineVariant: 0xFFC2CBC9,
      error: 0xFFBA1A1A,
      onError: 0xFFFFFFFF,
      errorContainer: 0xFFFFDAD6,
      onErrorContainer: 0xFF410002,
    );
  });

  test('dark color scheme roles match the design system', () {
    expect(darkColorScheme.brightness, Brightness.dark);
    _expectRoles(
      darkColorScheme,
      primary: 0xFF5FD4CB,
      onPrimary: 0xFF003734,
      primaryContainer: 0xFF00504C,
      onPrimaryContainer: 0xFFA6F0E8,
      surface: 0xFF0F1414,
      surfaceContainer: 0xFF1A2120,
      surfaceContainerHigh: 0xFF242B2B,
      onSurface: 0xFFDDE4E3,
      onSurfaceVariant: 0xFFBEC9C7,
      outline: 0xFF89938F,
      outlineVariant: 0xFF3F4947,
      error: 0xFFFFB4AB,
      onError: 0xFF690005,
      errorContainer: 0xFF93000A,
      onErrorContainer: 0xFFFFDAD6,
    );
  });
}

void _expectRoles(
  ColorScheme scheme, {
  required int primary,
  required int onPrimary,
  required int primaryContainer,
  required int onPrimaryContainer,
  required int surface,
  required int surfaceContainer,
  required int surfaceContainerHigh,
  required int onSurface,
  required int onSurfaceVariant,
  required int outline,
  required int outlineVariant,
  required int error,
  required int onError,
  required int errorContainer,
  required int onErrorContainer,
}) {
  expect(scheme.primary, Color(primary));
  expect(scheme.onPrimary, Color(onPrimary));
  expect(scheme.primaryContainer, Color(primaryContainer));
  expect(scheme.onPrimaryContainer, Color(onPrimaryContainer));
  expect(scheme.surface, Color(surface));
  expect(scheme.surfaceContainer, Color(surfaceContainer));
  expect(scheme.surfaceContainerHigh, Color(surfaceContainerHigh));
  expect(scheme.onSurface, Color(onSurface));
  expect(scheme.onSurfaceVariant, Color(onSurfaceVariant));
  expect(scheme.outline, Color(outline));
  expect(scheme.outlineVariant, Color(outlineVariant));
  expect(scheme.error, Color(error));
  expect(scheme.onError, Color(onError));
  expect(scheme.errorContainer, Color(errorContainer));
  expect(scheme.onErrorContainer, Color(onErrorContainer));
}

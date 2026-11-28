import 'package:material_ui/material_ui.dart';

const _seedColor = Color(0xFF0B6E69);

final ColorScheme lightColorScheme = ColorScheme.fromSeed(seedColor: _seedColor)
    .copyWith(
      primary: const Color(0xFF0B6E69),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFC4ECE8),
      onPrimaryContainer: const Color(0xFF00332F),
      surface: const Color(0xFFF7F9F9),
      surfaceContainer: const Color(0xFFEEF2F2),
      surfaceContainerHigh: const Color(0xFFE4EAEA),
      onSurface: const Color(0xFF161D1D),
      onSurfaceVariant: const Color(0xFF45524F),
      outline: const Color(0xFF6F7B79),
      outlineVariant: const Color(0xFFC2CBC9),
      error: const Color(0xFFBA1A1A),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
    );

final ColorScheme darkColorScheme =
    ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF5FD4CB),
      onPrimary: const Color(0xFF003734),
      primaryContainer: const Color(0xFF00504C),
      onPrimaryContainer: const Color(0xFFA6F0E8),
      surface: const Color(0xFF0F1414),
      surfaceContainer: const Color(0xFF1A2120),
      surfaceContainerHigh: const Color(0xFF242B2B),
      onSurface: const Color(0xFFDDE4E3),
      onSurfaceVariant: const Color(0xFFBEC9C7),
      outline: const Color(0xFF89938F),
      outlineVariant: const Color(0xFF3F4947),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
    );

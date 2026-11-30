import 'package:material_ui/material_ui.dart';

const _daySeedColor = Color(0xFF0B6B63);
const _nightSeedColor = Color(0xFF5EEAD4);

final ColorScheme lightColorScheme =
    ColorScheme.fromSeed(seedColor: _daySeedColor).copyWith(
      primary: const Color(0xFF0B6B63),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFDDF0EC),
      onPrimaryContainer: const Color(0xFF0B4F4A),
      surface: const Color(0xFFF4F6F9),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFFFFFFF),
      surfaceContainer: const Color(0xFFEDF0F4),
      surfaceContainerHigh: const Color(0xFFE4E8EE),
      surfaceContainerHighest: const Color(0xFFD9DFE7),
      onSurface: const Color(0xFF0F141C),
      onSurfaceVariant: const Color(0xFF5A616B),
      outline: const Color(0xFF7A8391),
      outlineVariant: const Color(0xFFE3E7EC),
      error: const Color(0xFFBA1A1A),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
    );

final ColorScheme darkColorScheme =
    ColorScheme.fromSeed(
      seedColor: _nightSeedColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF5EEAD4),
      onPrimary: const Color(0xFF04201C),
      primaryContainer: const Color(0xFF1B2F34),
      onPrimaryContainer: const Color(0xFF5EEAD4),
      surface: const Color(0xFF0B0F14),
      surfaceContainerLowest: const Color(0xFF080B0F),
      surfaceContainerLow: const Color(0xFF141A22),
      surfaceContainer: const Color(0xFF1A222C),
      surfaceContainerHigh: const Color(0xFF1E2733),
      surfaceContainerHighest: const Color(0xFF263140),
      onSurface: const Color(0xFFF2F4F8),
      onSurfaceVariant: const Color(0xFFA0A9B5),
      outline: const Color(0xFF6B7889),
      outlineVariant: const Color(0xFF1E2733),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
    );

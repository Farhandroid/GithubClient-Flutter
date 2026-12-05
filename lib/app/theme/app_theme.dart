import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  /// Day. [isBoldText] draws every style one weight step heavier.
  static ThemeData light({bool isBoldText = false}) {
    return _theme(lightColorScheme, AppColors.light, isBoldText: isBoldText);
  }

  /// Night. [isBoldText] draws every style one weight step heavier.
  static ThemeData dark({bool isBoldText = false}) {
    return _theme(darkColorScheme, AppColors.dark, isBoldText: isBoldText);
  }

  static ThemeData _theme(
    ColorScheme colorScheme,
    AppColors colors, {
    required bool isBoldText,
  }) {
    final base = ThemeData(
      colorScheme: colorScheme,
      fontFamily: AppFonts.sans,
      textTheme: isBoldText
          ? AppTypography.boldTextTheme
          : AppTypography.textTheme,
      useMaterial3: true,
    );

    return base.copyWith(
      appBarTheme: AppBarThemeData(
        backgroundColor: colorScheme.surface,
        centerTitle: false,
        foregroundColor: colorScheme.onSurface,
        scrolledUnderElevation: 0,
        titleTextStyle: base.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: colorScheme.primaryContainer,
        labelStyle: base.textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      extensions: <ThemeExtension<dynamic>>[
        colors,
        AppTextStyles.fromColorScheme(colorScheme, isBoldText: isBoldText),
      ],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppSizes.tapTarget),
          shape: const StadiumBorder(),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minVerticalPadding: AppSpacing.md,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.tapTarget),
          shape: const StadiumBorder(),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      scaffoldBackgroundColor: colorScheme.surface,
    );
  }
}

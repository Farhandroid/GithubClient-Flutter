import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/offline_cache_manager.dart';
import '../../helpers/pending_user_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  test('light and dark themes register extensions and component themes', () {
    _expectComponentTheme(AppTheme.light(), lightColorScheme, AppColors.light);
    _expectComponentTheme(AppTheme.dark(), darkColorScheme, AppColors.dark);
  });

  testWidgets('App follows the platform brightness', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(
        ProviderScope(overrides: [pendingUsersOverride], child: const App()),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final expected = brightness == Brightness.dark
          ? darkColorScheme.primary
          : lightColorScheme.primary;
      expect(
        Theme.of(tester.element(find.byType(UserListScreen)))
            .colorScheme
            .primary,
        expected,
      );
    }
  });

  test('bold text themes use the heavier text styles', () {
    for (final theme in [
      AppTheme.light(isBoldText: true),
      AppTheme.dark(isBoldText: true),
    ]) {
      expect(
        theme.textTheme.bodyLarge?.fontVariations,
        AppFonts.weight(FontWeight.w600),
      );
      expect(
        theme.textTheme.titleMedium?.fontVariations,
        AppFonts.weight(FontWeight.w700),
      );
      expect(
        theme.extension<AppTextStyles>()!.monoSmall.fontVariations,
        AppFonts.weight(FontWeight.w600),
      );
    }
    expect(
      AppTheme.light().textTheme.bodyLarge?.fontVariations,
      AppFonts.weight(FontWeight.w400),
    );
  });

  testWidgets('App follows Bold Text and draws text heavier', (tester) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    for (final isBoldText in [false, true]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(boldText: isBoldText);
      await tester.pumpWidget(
        ProviderScope(overrides: [pendingUsersOverride], child: const App()),
      );
      await tester.pump(kThemeAnimationDuration);

      final title = tester.widget<RichText>(
        find.descendant(
          of: find.text('People'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        title.text.style?.fontVariations,
        AppFonts.weight(isBoldText ? FontWeight.w700 : FontWeight.w600),
      );
    }
  });

  testWidgets(
    'turning Bold Text on keeps the loaded users without refetching',
    (tester) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final repository = _CountingUserRepository();
      final app = ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(repository),
          userAvatarCacheManagerProvider.overrideWithValue(
            OfflineCacheManager(),
          ),
        ],
        child: const App(),
      );

      await tester.pumpWidget(app);
      await tester.pump();
      expect(find.text('mojombo'), findsOneWidget);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(boldText: true);
      await tester.pump(kThemeAnimationDuration);

      expect(find.text('mojombo'), findsOneWidget);
      expect(repository.fetchCount, 1);
    },
  );

  testWidgets('pumpApp defaults to the light theme', (tester) async {
    await tester.pumpApp(const SizedBox.shrink());

    expect(
      Theme.of(tester.element(find.byType(SizedBox))).colorScheme.primary,
      lightColorScheme.primary,
    );
  });
}

void _expectComponentTheme(
  ThemeData theme,
  ColorScheme scheme,
  AppColors colors,
) {
  expect(theme.useMaterial3, isTrue);
  expect(theme.scaffoldBackgroundColor, scheme.surface);
  expect(theme.extension<AppColors>(), colors);
  expect(
    theme.extension<AppTextStyles>()?.monoSmall.color,
    scheme.onSurfaceVariant,
  );

  expect(theme.appBarTheme.backgroundColor, scheme.surface);
  expect(theme.appBarTheme.foregroundColor, scheme.onSurface);
  expect(theme.appBarTheme.scrolledUnderElevation, 0);
  expect(theme.appBarTheme.centerTitle, isFalse);

  expect(theme.cardTheme.color, scheme.surfaceContainerLow);
  expect(theme.cardTheme.elevation, 0);
  expect(theme.cardTheme.margin, EdgeInsets.zero);
  expect(theme.cardTheme.clipBehavior, Clip.antiAlias);
  final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
  expect(cardShape.side, BorderSide.none);
  expect(cardShape.borderRadius, BorderRadius.circular(AppRadius.lg));

  expect(theme.textTheme.bodyMedium?.fontFamily, AppFonts.sans);
  expect(theme.textTheme.titleMedium?.fontSize, 17);
  expect(theme.appBarTheme.titleTextStyle?.fontSize, 17);
  expect(theme.appBarTheme.titleTextStyle?.color, scheme.onSurface);

  const states = <WidgetState>{};
  expect(
    theme.filledButtonTheme.style?.minimumSize?.resolve(states),
    const Size(64, AppSizes.tapTarget),
  );
  expect(
    theme.filledButtonTheme.style?.shape?.resolve(states),
    const StadiumBorder(),
  );
  expect(
    theme.outlinedButtonTheme.style?.minimumSize?.resolve(states),
    const Size(64, AppSizes.tapTarget),
  );
  expect(
    theme.outlinedButtonTheme.style?.shape?.resolve(states),
    const StadiumBorder(),
  );
  expect(
    theme.outlinedButtonTheme.style?.side?.resolve(states)?.color,
    scheme.outline,
  );

  expect(theme.chipTheme.backgroundColor, scheme.primaryContainer);
  expect(theme.chipTheme.labelStyle?.color, scheme.onPrimaryContainer);
  expect(
    theme.chipTheme.labelStyle?.fontSize,
    theme.textTheme.labelMedium?.fontSize,
  );
  expect(theme.chipTheme.shape, const StadiumBorder());
  expect(theme.chipTheme.side, BorderSide.none);

  expect(theme.dividerTheme.color, scheme.outlineVariant);
  expect(theme.dividerTheme.thickness, 1);
  expect(theme.dividerTheme.space, 1);

  expect(theme.listTileTheme.minVerticalPadding, AppSpacing.md);
  expect(
    theme.listTileTheme.contentPadding,
    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
  );
  expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
}

final class _CountingUserRepository implements UserRepository {
  int fetchCount = 0;

  @override
  Future<UserPage> getUsers({required int? since}) async {
    fetchCount++;
    return const UserPage(
      users: [User(id: 1, login: 'mojombo', avatarUrl: 'https://a.test/1')],
      nextSince: null,
    );
  }
}

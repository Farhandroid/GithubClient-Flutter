import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app_semantics_locale.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/soft_icon_button.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/external_url.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/repo_detail_screen.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/widgets/repo_detail_skeleton.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../helpers/accessibility_guidelines.dart';
import '../../../helpers/rendered_text.dart';
import '../fake_webview_platform.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final backButton = find.byTooltip(
    const DefaultMaterialLocalizations().backButtonTooltip,
  );
  late FakeWebViewPlatform platform;
  late List<Uri> opened;

  setUp(() {
    platform = FakeWebViewPlatform();
    WebViewPlatform.instance = platform;
    opened = [];
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    String owner = 'octocat',
    String name = 'Hello-World',
    ThemeMode themeMode = ThemeMode.light,
    Size? size,
    bool disableAnimations = false,
  }) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final isBoldText = tester.platformDispatcher.accessibilityFeatures.boldText;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          externalUrlProvider.overrideWithValue(_RecordingUrl(opened)),
        ],
        child: MaterialApp(
          builder: (context, child) => AppSemanticsLocale(child: child!),
          darkTheme: AppTheme.dark(isBoldText: isBoldText),
          home: Builder(
            builder: (context) {
              final screen = RepoDetailScreen(owner: owner, name: name);
              if (!disableAnimations) {
                return screen;
              }
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: screen,
              );
            },
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(isBoldText: isBoldText),
          themeMode: themeMode,
        ),
      ),
    );
    await tester.pump();
  }

  /// Opens the screen on top of a home route, so back can leave it.
  Future<void> pumpRoutedScreen(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Text('home')),
        GoRoute(
          path: '/repos/:owner/:name',
          builder: (context, state) => RepoDetailScreen(
            owner: state.pathParameters['owner'] ?? '',
            name: state.pathParameters['name'] ?? '',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          externalUrlProvider.overrideWithValue(_RecordingUrl(opened)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
        ),
      ),
    );
    unawaited(router.push('/repos/octocat/Hello-World'));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('at 200% text the name and owner take up to 2 lines', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(
      tester,
      owner: 'octocat-with-a-long-name',
      name: 'Hello-World-with-a-much-longer-repository-name',
      size: const Size(360, 640),
    );

    final name = find.text('Hello-World-with-a-much-longer-repository-name');
    expect(renderedParagraph(tester, name).maxLines, 2);
    expect(renderedLineCount(tester, name), 2);
    expect(
      renderedParagraph(tester, find.text('octocat-with-a-long-name')).maxLines,
      2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the name and loads the GitHub page', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Hello-World'), findsOneWidget);
    final title = tester.widget<Text>(find.text('Hello-World'));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(platform.controller?.javaScriptMode, JavaScriptMode.unrestricted);
    expect(platform.controller?.javaScriptChannels, isEmpty);
    expect(platform.controller?.loadFileCount, 0);
    expect(
      platform.controller?.loaded,
      Uri.parse('https://github.com/octocat/Hello-World'),
    );
    expect(find.byType(RepoDetailSkeleton), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name draws a soft header over the backdrop', (tester) async {
      await pumpScreen(tester, themeMode: mode);

      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(PageBackdrop), findsOneWidget);
      expect(find.byType(SoftIconButton), findsNWidgets(3));
      expect(find.byTooltip(l10n.repoDetailOpenInBrowser), findsOneWidget);
      expect(find.byTooltip(l10n.repoDetailReload), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Hello-World')),
        isSemantics(
          label: 'Hello-World\noctocat',
          isHeader: true,
          namesRoute: true,
        ),
      );
      final owner = tester.widget<Text>(find.text('octocat'));
      expect(owner.style, theme.extension<AppTextStyles>()!.monoSmall);
      final skeletonGround = tester.widget<ColoredBox>(
        find
            .ancestor(
              of: find.byType(RepoDetailSkeleton),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(skeletonGround.color, theme.colorScheme.surface);
    });
  }

  testWidgets('the first-load skeleton covers the whole web view', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(412, 915));

    final skeletonGround = find
        .ancestor(
          of: find.byType(RepoDetailSkeleton),
          matching: find.byType(ColoredBox),
        )
        .first;
    final webView = tester.getRect(find.byType(WebViewWidget));
    expect(webView.width, 412);
    expect(tester.getRect(skeletonGround), webView);
  });

  testWidgets('disables open and reload for an invalid repository path', (
    tester,
  ) async {
    await pumpScreen(tester, owner: 'bad owner', name: '..');

    for (final tooltip in [
      l10n.repoDetailOpenInBrowser,
      l10n.repoDetailReload,
    ]) {
      expect(
        tester.getSemantics(
          find.descendant(
            of: find.byTooltip(tooltip),
            matching: find.byType(Icon),
          ),
        ),
        isSemantics(
          tooltip: tooltip,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    }
  });

  testWidgets('hides the skeleton after the first page and shows a bar later', (
    tester,
  ) async {
    await pumpScreen(tester);
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(find.byType(RepoDetailSkeleton), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    platform.delegate!.onPageStarted!.call(
      'https://github.com/octocat/Hello-World/issues',
    );
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(RepoDetailSkeleton), findsNothing);

    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World/issues',
    );
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets(
    'hides the page from screen readers and taps under the skeleton',
    (tester) async {
      final webPage = find.semantics.byLabel(
        FakePlatformWebViewWidget.semanticsLabel,
      );
      bool tapReachesWebPage() {
        final webPageBox = tester.renderObject(
          find.descendant(
            of: find.byType(WebViewWidget),
            matching: find.byType(ColoredBox),
          ),
        );
        final center = tester.getCenter(find.byType(WebViewWidget));
        return tester
            .hitTestOnBinding(center)
            .path
            .any((entry) => entry.target == webPageBox);
      }

      await pumpScreen(tester);

      expect(find.semantics.byLabel(l10n.commonLoading), findsOneWidget);
      expect(webPage, findsNothing);
      expect(tapReachesWebPage(), isFalse);

      platform.delegate!.onPageFinished!.call(
        'https://github.com/octocat/Hello-World',
      );
      await tester.pump();

      expect(find.byType(RepoDetailSkeleton), findsOneWidget);
      expect(find.semantics.byLabel(l10n.commonLoading), findsNothing);
      expect(webPage, findsOneWidget);
      expect(tapReachesWebPage(), isTrue);
    },
  );

  testWidgets('labels and announces the progress bar of a later load', (
    tester,
  ) async {
    await pumpScreen(tester);
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    tester.takeAnnouncements();

    platform.delegate!.onPageStarted!.call(
      'https://github.com/octocat/Hello-World/issues',
    );
    await tester.pump();

    expect(
      tester.getSemantics(find.byType(LinearProgressIndicator)),
      isSemantics(label: l10n.commonLoading),
    );
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement(l10n.commonLoading),
    ]);
  });

  testWidgets('opens the repository in the browser and reloads', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip(l10n.repoDetailOpenInBrowser));
    await tester.pump();
    expect(opened, [Uri.parse('https://github.com/octocat/Hello-World')]);

    await tester.tap(find.byTooltip(l10n.repoDetailReload));
    await tester.pump();
    expect(platform.controller?.reloadCount, 1);
  });

  testWidgets('follows the navigation policy', (tester) async {
    await pumpScreen(tester);
    final decide = platform.delegate!.onNavigationRequest!;

    expect(
      await decide(
        const NavigationRequest(
          url: 'https://github.com/octocat/Hello-World/issues',
          isMainFrame: true,
        ),
      ),
      NavigationDecision.navigate,
    );
    expect(
      await decide(
        const NavigationRequest(
          url: 'https://gist.github.com/octocat/1',
          isMainFrame: true,
        ),
      ),
      NavigationDecision.prevent,
    );
    expect(opened, [Uri.parse('https://gist.github.com/octocat/1')]);
    expect(
      await decide(
        const NavigationRequest(url: 'javascript:alert(1)', isMainFrame: true),
      ),
      NavigationDecision.prevent,
    );
    expect(
      await decide(
        const NavigationRequest(url: 'data:text/html,hello', isMainFrame: true),
      ),
      NavigationDecision.prevent,
    );
    expect(
      await decide(
        const NavigationRequest(url: 'file:///tmp/x', isMainFrame: true),
      ),
      NavigationDecision.prevent,
    );
    expect(
      await decide(
        const NavigationRequest(
          url: 'http://github.com/octocat/Hello-World',
          isMainFrame: true,
        ),
      ),
      NavigationDecision.prevent,
    );
    expect(opened, [Uri.parse('https://gist.github.com/octocat/1')]);
  });

  testWidgets('blocks an iframe from another host without opening it', (
    tester,
  ) async {
    await pumpScreen(tester);
    final decide = platform.delegate!.onNavigationRequest!;

    expect(
      await decide(
        const NavigationRequest(
          url: 'https://viewscreen.githubusercontent.com/markdown/mermaid',
          isMainFrame: false,
        ),
      ),
      NavigationDecision.prevent,
    );
    expect(opened, isEmpty);
  });

  testWidgets('shows a main-frame error and retries', (tester) async {
    await pumpScreen(tester);
    platform.delegate!.onWebResourceError!.call(
      const WebResourceError(
        errorCode: 1,
        description: 'image failed',
        isForMainFrame: false,
      ),
    );
    await tester.pump();
    expect(find.text(l10n.repoDetailLoadError), findsNothing);

    platform.delegate!.onWebResourceError!.call(
      const WebResourceError(
        errorCode: 2,
        description: 'page failed',
        isForMainFrame: true,
      ),
    );
    await tester.pump();

    expect(find.text(l10n.repoDetailLoadError), findsOneWidget);
    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();

    expect(platform.controller?.reloadCount, 1);
    expect(find.text(l10n.repoDetailLoadError), findsNothing);
  });

  testWidgets('keeps the error when the failed page reports finished', (
    tester,
  ) async {
    await pumpScreen(tester);
    platform.delegate!.onPageStarted!.call(
      'https://github.com/octocat/Hello-World',
    );
    platform.delegate!.onWebResourceError!.call(
      const WebResourceError(
        errorCode: -2,
        description: 'net::ERR_INTERNET_DISCONNECTED',
        isForMainFrame: true,
      ),
    );
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();

    expect(find.text(l10n.repoDetailLoadError), findsOneWidget);
  });

  testWidgets('ignores a load that a newer navigation cancelled', (
    tester,
  ) async {
    await pumpScreen(tester);
    platform.delegate!.onWebResourceError!.call(
      const WebResourceError(
        errorCode: -999,
        description: 'cancelled',
        isForMainFrame: true,
      ),
    );
    await tester.pump();

    expect(find.text(l10n.repoDetailLoadError), findsNothing);
  });

  testWidgets('goes back in the page before leaving the screen', (
    tester,
  ) async {
    await pumpRoutedScreen(tester);

    platform.controller!.canGoBackValue = true;
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();

    await tester.tap(backButton);
    await tester.pump();

    expect(platform.controller?.goBackCount, 1);
    expect(find.byType(RepoDetailScreen), findsOneWidget);

    final context = tester.element(find.byType(RepoDetailScreen));
    Navigator.of(context).maybePop();
    await tester.pump();
    expect(platform.controller?.goBackCount, 2);
    expect(find.byType(RepoDetailScreen), findsOneWidget);

    platform.controller!.canGoBackValue = false;
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();
    await tester.tap(backButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(RepoDetailScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('system back goes back after an in-page URL change', (
    tester,
  ) async {
    await pumpRoutedScreen(tester);

    platform.controller!.canGoBackValue = true;
    platform.delegate!.onUrlChange!.call(
      const UrlChange(url: 'https://github.com/octocat/Hello-World/issues'),
    );
    await tester.pump();

    final context = tester.element(find.byType(RepoDetailScreen));
    Navigator.of(context).maybePop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(platform.controller?.goBackCount, 1);
    expect(find.byType(RepoDetailScreen), findsOneWidget);
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name paints the web view in the surface color', (
      tester,
    ) async {
      await pumpScreen(tester, themeMode: mode);

      expect(platform.controller?.backgroundColors, [
        theme.colorScheme.surface,
      ]);
    });
  }

  testWidgets('a theme switch repaints the web view without reloading', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = platform.controller;

    await pumpScreen(tester, themeMode: ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 300));

    expect(platform.controller, same(controller));
    expect(
      controller?.backgroundColors.last,
      AppTheme.dark().colorScheme.surface,
    );
    expect(controller?.reloadCount, 0);
    expect(controller?.loadRequestCount, 1);
  });

  testWidgets('rotating keeps the page without loading it again', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(412, 915));
    final controller = platform.controller;
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump(const Duration(milliseconds: 200));

    await pumpScreen(tester, size: const Size(915, 412));

    expect(platform.controller, same(controller));
    expect(controller?.loadRequestCount, 1);
    expect(controller?.reloadCount, 0);
    expect(find.byType(RepoDetailSkeleton), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not load an invalid repository path', (tester) async {
    await pumpScreen(tester, owner: 'bad name');

    expect(find.text(l10n.repoDetailInvalidPath), findsOneWidget);
    expect(find.text(l10n.repoDetailLoadError), findsNothing);
    expect(platform.controller, isNull);
    expect(find.byType(WebViewWidget), findsNothing);
    expect(find.text(l10n.commonTryAgain), findsNothing);
  });

  testWidgets('the first load is still when motion is reduced', (tester) async {
    await pumpScreen(tester, disableAnimations: true);

    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(RepoDetailSkeleton), findsOneWidget);

    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();

    expect(find.byType(RepoDetailSkeleton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('accessibility', () {
    Future<void> finishFirstPage(WidgetTester tester) async {
      platform.delegate!.onPageFinished!.call(
        'https://github.com/octocat/Hello-World',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
    }

    testAccessibilityGuidelines('first load', (tester, themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    });

    testAccessibilityGuidelines('loaded', (tester, themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      await finishFirstPage(tester);
      expect(find.byType(RepoDetailSkeleton), findsNothing);
    });

    testAccessibilityGuidelines('reloading', (tester, themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      await finishFirstPage(tester);
      platform.delegate!.onPageStarted!.call(
        'https://github.com/octocat/Hello-World',
      );
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testAccessibilityGuidelines('error', (tester, themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      platform.delegate!.onWebResourceError!.call(
        const WebResourceError(
          errorCode: 2,
          description: 'page failed',
          isForMainFrame: true,
        ),
      );
      await tester.pump();
      expect(find.text(l10n.commonTryAgain), findsOneWidget);
    });

    testAccessibilityGuidelines('invalid path', (tester, themeMode) async {
      await pumpScreen(
        tester,
        owner: 'bad owner',
        name: '..',
        themeMode: themeMode,
      );
      expect(find.text(l10n.repoDetailInvalidPath), findsOneWidget);
    });
  });
}

final class _RecordingUrl implements ExternalUrl {
  new(this.opened);

  final List<Uri> opened;

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

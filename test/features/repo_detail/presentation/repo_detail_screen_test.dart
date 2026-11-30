import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/external_url.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/repo_detail_screen.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/widgets/repo_detail_skeleton.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../fake_webview_platform.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          externalUrlProvider.overrideWithValue(_RecordingUrl(opened)),
        ],
        child: MaterialApp(
          darkTheme: AppTheme.dark(),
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
          theme: AppTheme.light(),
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

    await tester.tap(find.byType(BackButton));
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
    await tester.tap(find.byType(BackButton));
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

  testWidgets('does not load an invalid repository path', (tester) async {
    await pumpScreen(tester, owner: 'bad name');

    expect(find.text(l10n.repoDetailLoadError), findsOneWidget);
    expect(platform.controller, isNull);
    expect(find.byType(WebViewWidget), findsNothing);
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

  testWidgets('fits every size in both themes at 200% text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const sizes = [
      Size(360, 640),
      Size(412, 915),
      Size(915, 412),
      Size(1280, 800),
    ];

    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      for (final size in sizes) {
        await pumpScreen(tester, themeMode: themeMode, size: size);
        expect(find.byType(SkeletonBox), findsWidgets);
        expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }

    await pumpScreen(tester, size: const Size(360, 640));
    platform.delegate!.onPageFinished!.call(
      'https://github.com/octocat/Hello-World',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility_guidelines.dart';

void main() {
  test('covers both themes, every window and text scale, and bold text', () {
    final descriptions = accessibilityVariants.map((v) => v.description);

    expect(accessibilityVariants, hasLength(50));
    expect(descriptions.toSet(), hasLength(accessibilityVariants.length));
    expect(accessibilityVariants.map((v) => v.themeMode).toSet(), {
      ThemeMode.light,
      ThemeMode.dark,
    });
    expect(
      accessibilityVariants.map((v) => v.windowSize).toSet(),
      accessibilityWindowSizes.values.toSet(),
    );
    expect(
      accessibilityVariants.map((v) => v.textScale).toSet(),
      accessibilityTextScales.toSet(),
    );
    expect(
      accessibilityVariants.where((v) => v.isBoldText).map((v) => v.textScale),
      everyElement(lessThanOrEqualTo(2)),
    );
  });

  test('describes a variant in words', () {
    const variant = AccessibilityVariant(
      themeMode: ThemeMode.dark,
      windowName: 'small phone',
      windowSize: Size(360, 640),
      textScale: 2,
      isBoldText: true,
    );

    expect(variant.description, 'dark, small phone, 200% text, bold text');
  });

  testWidgets('applies the window and text settings to the app', (
    tester,
  ) async {
    const variant = AccessibilityVariant(
      themeMode: ThemeMode.light,
      windowName: 'small phone landscape',
      windowSize: Size(640, 360),
      textScale: 3.1,
      isBoldText: true,
    );
    late MediaQueryData media;

    variant.apply(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            media = MediaQuery.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(media.size, const Size(640, 360));
    expect(media.textScaler.scale(10), 31);
    expect(media.boldText, isTrue);
  });

  testWidgets('passes a screen that meets the guidelines', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(onPressed: () {}, child: const Text('Go')),
          ),
        ),
      ),
    );

    await expectMeetsAccessibilityGuidelines(tester);
  });

  testWidgets('fails a screen that overflows', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 100,
            height: 10,
            child: Column(children: [SizedBox(height: 40)]),
          ),
        ),
      ),
    );

    await expectLater(
      expectMeetsAccessibilityGuidelines(tester),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('fails a tap target that is too small', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox.square(
            dimension: 20,
            child: Semantics(
              label: 'Tiny',
              button: true,
              onTap: () {},
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      expectMeetsAccessibilityGuidelines(tester),
      throwsA(isA<TestFailure>()),
    );
  });

  group('names the route once', () {
    Widget screen(List<Widget> routeNames) {
      return MaterialApp(home: Column(children: routeNames));
    }

    Widget routeName(String label) {
      return Semantics(label: label, namesRoute: true, child: Text(label));
    }

    testWidgets('passes one route name', (tester) async {
      await tester.pumpWidget(screen([routeName('People')]));

      expectNamesRouteOnce(tester);
    });

    testWidgets('fails no route name', (tester) async {
      await tester.pumpWidget(screen([const Text('People')]));

      expect(() => expectNamesRouteOnce(tester), throwsA(isA<TestFailure>()));
    });

    testWidgets('fails two route names', (tester) async {
      await tester.pumpWidget(
        screen([routeName('People'), routeName('Profile')]),
      );

      expect(() => expectNamesRouteOnce(tester), throwsA(isA<TestFailure>()));
    });
  });

  group('labels marked English', () {
    Widget screen(Locale? locale) {
      return MaterialApp(
        home: Semantics(
          localeForSubtree: locale,
          child: const Column(children: [Text('People'), Text('mojombo')]),
        ),
      );
    }

    testWidgets('passes labels marked English', (tester) async {
      await tester.pumpWidget(screen(const Locale('en')));

      expectLabelsMarkedEnglish(tester);
    });

    testWidgets('fails labels with no locale', (tester) async {
      await tester.pumpWidget(screen(null));

      expect(
        () => expectLabelsMarkedEnglish(tester),
        throwsA(isA<TestFailure>()),
      );
    });

    testWidgets('fails labels marked Japanese', (tester) async {
      await tester.pumpWidget(screen(const Locale('ja')));

      expect(
        () => expectLabelsMarkedEnglish(tester),
        throwsA(isA<TestFailure>()),
      );
    });
  });

  group('text cut with an ellipsis', () {
    Widget screen(Text text) {
      return MaterialApp(
        home: Center(child: SizedBox(width: 100, child: text)),
      );
    }

    const longName = 'Tom Preston-Werner and a much longer name';

    testWidgets('passes text shown in full', (tester) async {
      await tester.pumpWidget(screen(const Text(longName)));

      expectNoTextCutWithEllipsis(tester);
    });

    testWidgets('fails text cut with an ellipsis', (tester) async {
      await tester.pumpWidget(
        screen(
          const Text(longName, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );

      expect(
        () => expectNoTextCutWithEllipsis(tester),
        throwsA(isA<TestFailure>()),
      );
    });

    testWidgets('leaves out one-line text without an ellipsis', (tester) async {
      await tester.pumpWidget(screen(const Text(longName, maxLines: 1)));

      expectNoTextCutWithEllipsis(tester);
    });
  });
}

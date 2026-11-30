import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  Gradient gradientOf(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(PageBackdrop),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).gradient!;
  }

  testWidgets('day shows a teal wash that fades into the surface', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: PageBackdrop(child: Text('content'))),
    );

    final theme = AppTheme.light();
    final gradient = gradientOf(tester) as LinearGradient;
    expect(gradient.colors, [
      AppColors.light.backdropTint,
      theme.colorScheme.surface,
    ]);
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    expect(find.byType(Align), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('night shows a mint glow at the requested corner', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(
        body: PageBackdrop(
          glowAlignment: Alignment.topCenter,
          child: Text('content'),
        ),
      ),
      themeMode: ThemeMode.dark,
    );

    final tint = AppColors.dark.backdropTint;
    final gradient = gradientOf(tester) as RadialGradient;
    expect(gradient.colors, [tint, tint.withAlpha(0)]);
    expect(
      tester.widget<Align>(find.byType(Align)).alignment,
      Alignment.topCenter,
    );
    expect(
      tester.getSize(
        find
            .ancestor(
              of: find.byType(DecoratedBox).first,
              matching: find.byType(SizedBox),
            )
            .first,
      ),
      const Size.square(AppSizes.glowSize),
    );
  });

  testWidgets('night glow defaults to the top end corner', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: PageBackdrop(child: Text('content'))),
      themeMode: ThemeMode.dark,
    );

    expect(
      tester.widget<Align>(find.byType(Align)).alignment,
      AlignmentDirectional.topEnd,
    );
  });

  testWidgets('backdrop is decorative: no semantics, no hits, fixed height', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: PageBackdrop(child: SizedBox.expand())),
    );

    final band = tester.renderObject(
      find.descendant(
        of: find.byType(PageBackdrop),
        matching: find.byType(DecoratedBox),
      ),
    );
    final hits = tester.hitTestOnBinding(const Offset(20, 20));
    expect(hits.path.where((entry) => entry.target == band), isEmpty);
    expect(
      find.descendant(
        of: find.byType(PageBackdrop),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(PageBackdrop),
              matching: find.byType(IgnorePointer),
            ),
          )
          .height,
      AppSizes.backdropHeight,
    );
  });

  testWidgets('night glow follows the text direction', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: PageBackdrop(child: SizedBox.expand()),
        ),
      ),
      themeMode: ThemeMode.dark,
    );

    final glow = tester.getRect(
      find
          .ancestor(
            of: find.descendant(
              of: find.byType(PageBackdrop),
              matching: find.byType(DecoratedBox),
            ),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(glow.left, 0);
  });

  for (final (name, mode) in [
    ('day', ThemeMode.light),
    ('night', ThemeMode.dark),
  ]) {
    testWidgets('$name fits portrait and landscape at 200% text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);

      for (final size in const [Size(360, 640), Size(915, 412)]) {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        await tester.pumpApp(
          const Scaffold(
            body: PageBackdrop(child: Center(child: Text('content'))),
          ),
          themeMode: mode,
        );

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    });
  }

  for (final (name, mode, icons) in [
    ('day', ThemeMode.light, Brightness.dark),
    ('night', ThemeMode.dark, Brightness.light),
  ]) {
    testWidgets('$name keeps the status bar icons readable', (tester) async {
      await tester.pumpApp(
        const Scaffold(body: PageBackdrop(child: Text('content'))),
        themeMode: mode,
      );

      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.descendant(
          of: find.byType(PageBackdrop),
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        ),
      );
      expect(region.value.statusBarIconBrightness, icons);
      expect(region.value.systemNavigationBarColor, isNull);
      expect(region.value.systemNavigationBarIconBrightness, isNull);
    });
  }
}

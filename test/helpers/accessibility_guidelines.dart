import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:material_ui/material_ui.dart';

/// Window sizes from design system §7, plus a small phone in landscape.
const accessibilityWindowSizes = <String, Size>{
  'small phone': Size(360, 640),
  'small phone landscape': Size(640, 360),
  'large phone': Size(412, 915),
  'phone landscape': Size(915, 412),
  'tablet landscape': Size(1280, 800),
};

/// 3.1 is the largest iOS accessibility text size (AX5); Android goes to 2.
const accessibilityTextScales = <double>[1, 2, 3.1];

/// One theme, window size, text scale and Bold Text setting.
final class AccessibilityVariant {
  const new({
    required this.themeMode,
    required this.windowName,
    required this.windowSize,
    required this.textScale,
    required this.isBoldText,
  });

  final ThemeMode themeMode;
  final String windowName;
  final Size windowSize;
  final double textScale;
  final bool isBoldText;

  String get description {
    final percent = (textScale * 100).round();
    final bold = isBoldText ? ', bold text' : '';
    return '${themeMode.name}, $windowName, $percent% text$bold';
  }

  /// Sets the window and the platform text settings, and resets them when
  /// the test ends.
  void apply(WidgetTester tester) {
    tester.view
      ..physicalSize = windowSize
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        boldText: isBoldText,
      );
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }
}

/// Every combination a screen state must pass. Bold Text is checked at 100%
/// and 200%; the largest text size is checked without it.
final List<AccessibilityVariant> accessibilityVariants = [
  for (final themeMode in const [ThemeMode.light, ThemeMode.dark])
    for (final window in accessibilityWindowSizes.entries)
      for (final textScale in accessibilityTextScales)
        for (final isBoldText in textScale > 2 ? [false] : [false, true])
          AccessibilityVariant(
            themeMode: themeMode,
            windowName: window.key,
            windowSize: window.value,
            textScale: textScale,
            isBoldText: isBoldText,
          ),
];

/// Fails when the last pump threw (for example an overflow) or when the
/// screen misses Flutter's tap target, label or text contrast guidelines.
Future<void> expectMeetsAccessibilityGuidelines(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Fails when any text on screen ends in an ellipsis because it was cut,
/// so names above 200% text are always shown in full.
///
/// Text clipped without an ellipsis (the profile's one-line stat values) is
/// left out: the test font draws every glyph 1 em wide, much wider than the
/// app's fonts, so it would fail text that fits with them.
void expectNoTextCutWithEllipsis(WidgetTester tester) {
  final paragraphs = tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  );
  for (final paragraph in paragraphs) {
    expect(
      paragraph.overflow == TextOverflow.ellipsis &&
          paragraph.didExceedMaxLines,
      isFalse,
      reason: '"${paragraph.text.toPlainText()}" is cut with an ellipsis.',
    );
  }
}

/// Fails unless exactly one semantics node names the route, so screen
/// readers announce one screen name when it opens.
void expectNamesRouteOnce(WidgetTester tester) {
  expect(
    find.semantics.byFlag(SemanticsFlag.namesRoute),
    findsOne,
    reason: 'Every screen state names its route exactly once.',
  );
}

/// Fails unless every labelled semantics node is marked English, so screen
/// readers use an English voice on a phone set to another language.
void expectLabelsMarkedEnglish(WidgetTester tester) {
  final labelledNodes = find.semantics
      .byPredicate((node) => node.label.isNotEmpty)
      .evaluate();
  expect(labelledNodes, isNotEmpty, reason: 'The screen has no labels.');
  for (final node in labelledNodes) {
    expect(
      node.getSemanticsData().locale,
      const Locale('en'),
      reason: '"${node.label}" is not marked English.',
    );
  }
}

/// Adds one test per [accessibilityVariants] entry for a screen state, one
/// test per window size that the state names its route exactly once, and
/// one test that its labels are marked English.
///
/// [pumpState] pumps the state in the given theme; the variant has already
/// set the window size and text settings.
void testAccessibilityGuidelines(
  String state,
  Future<void> Function(WidgetTester tester, ThemeMode themeMode) pumpState,
) {
  group('$state meets accessibility guidelines', () {
    for (final variant in accessibilityVariants) {
      testWidgets(variant.description, (tester) async {
        variant.apply(tester);
        await pumpState(tester, variant.themeMode);
        await expectMeetsAccessibilityGuidelines(tester);
        if (variant.textScale > AppTextLines.stackedLayoutTextScale) {
          expectNoTextCutWithEllipsis(tester);
        }
      });
    }
  });

  group('$state names the route once', () {
    for (final window in accessibilityWindowSizes.entries) {
      testWidgets(window.key, (tester) async {
        AccessibilityVariant(
          themeMode: ThemeMode.light,
          windowName: window.key,
          windowSize: window.value,
          textScale: 1,
          isBoldText: false,
        ).apply(tester);
        await pumpState(tester, ThemeMode.light);
        expectNamesRouteOnce(tester);
      });
    }
  });

  testWidgets('$state marks its labels as English', (tester) async {
    await pumpState(tester, ThemeMode.light);
    expectLabelsMarkedEnglish(tester);
  });
}

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'real_fonts.dart';
import 'rendered_text.dart';

void main() {
  /// The test font draws every glyph 1 em wide, so at size 10 a box 30 wide
  /// holds 3 characters per line.
  Future<RenderParagraph> pumpText(
    WidgetTester tester,
    String text, {
    String? fontFamily,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 30,
            child: Text(
              text,
              style: TextStyle(fontFamily: fontFamily, fontSize: 10),
            ),
          ),
        ),
      ),
    );
    return renderedParagraph(tester, find.text(text));
  }

  group('wordsBrokenAcrossLines', () {
    testWidgets('finds a word split across lines', (tester) async {
      final paragraph = await pumpText(tester, 'abcd');

      expect(wordsBrokenAcrossLines(paragraph), ['abcd']);
    });

    testWidgets('accepts a break after a space', (tester) async {
      final paragraph = await pumpText(tester, 'ab cd');

      expect(renderedLineCount(tester, find.text('ab cd')), 2);
      expect(wordsBrokenAcrossLines(paragraph), isEmpty);
    });

    testWidgets('accepts a break after a hyphen', (tester) async {
      final paragraph = await pumpText(tester, 'ab-cd');

      expect(renderedLineCount(tester, find.text('ab-cd')), 2);
      expect(wordsBrokenAcrossLines(paragraph), isEmpty);
    });

    testWidgets('accepts text on one line', (tester) async {
      final paragraph = await pumpText(tester, 'god');

      expect(wordsBrokenAcrossLines(paragraph), isEmpty);
    });
  });

  group('loadRealFonts', () {
    setUpAll(loadRealFonts);

    testWidgets('measures text with the app font', (tester) async {
      final paragraph = await pumpText(tester, 'i', fontFamily: AppFonts.sans);

      expect(paragraph.getMaxIntrinsicWidth(double.infinity), lessThan(10));
    });
  });
}

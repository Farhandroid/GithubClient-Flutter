import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The paragraph that draws [text], a finder for one `Text` widget.
RenderParagraph renderedParagraph(WidgetTester tester, Finder text) {
  return tester.renderObject<RenderParagraph>(text);
}

/// How many lines [text] is drawn on.
int renderedLineCount(WidgetTester tester, Finder text) {
  final paragraph = renderedParagraph(tester, text);
  final length = paragraph.text.toPlainText().length;
  return paragraph
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length))
      .map((box) => box.top)
      .toSet()
      .length;
}

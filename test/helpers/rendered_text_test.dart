import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rendered_text.dart';

void main() {
  testWidgets('counts the lines a text is drawn on', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 100,
            child: Column(
              children: [
                Text('one'),
                Text('one two three four five six seven eight nine ten'),
                Text('cut after two lines, however long it is', maxLines: 2),
              ],
            ),
          ),
        ),
      ),
    );

    expect(renderedLineCount(tester, find.text('one')), 1);
    expect(
      renderedLineCount(
        tester,
        find.text('one two three four five six seven eight nine ten'),
      ),
      greaterThan(2),
    );
    final cut = find.text('cut after two lines, however long it is');
    expect(renderedLineCount(tester, cut), 2);
    expect(renderedParagraph(tester, cut).didExceedMaxLines, isTrue);
  });
}

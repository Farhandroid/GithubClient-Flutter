import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app_semantics_locale.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget localized(Locale locale) {
    return Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: AppSemanticsLocale(
          child: Column(children: [Text('People'), Text('mojombo')]),
        ),
      ),
    );
  }

  Locale? localeOf(WidgetTester tester, String label) {
    return tester.getSemantics(find.text(label)).getSemanticsData().locale;
  }

  testWidgets('marks every node below it with the app locale', (tester) async {
    await tester.pumpWidget(localized(const Locale('en')));

    expect(localeOf(tester, 'People'), const Locale('en'));
    expect(localeOf(tester, 'mojombo'), const Locale('en'));
  });

  testWidgets('follows the app locale, not a fixed one', (tester) async {
    await tester.pumpWidget(localized(const Locale('ja')));

    expect(localeOf(tester, 'People'), const Locale('ja'));
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app_semantics_locale.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    ThemeMode themeMode = ThemeMode.light,
    List<Override> overrides = const [],
  }) {
    return pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: Builder(
          builder: (context) {
            final isBoldText = MediaQuery.boldTextOf(context);
            return MaterialApp(
              builder: (context, child) => AppSemanticsLocale(child: child!),
              darkTheme: AppTheme.dark(isBoldText: isBoldText),
              home: widget,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.light(isBoldText: isBoldText),
              themeMode: themeMode,
            );
          },
        ),
      ),
    );
  }
}

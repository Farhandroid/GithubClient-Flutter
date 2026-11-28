import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget, {ThemeMode themeMode = ThemeMode.light}) {
    return pumpWidget(
      ProviderScope(
        child: MaterialApp(
          darkTheme: AppTheme.dark(),
          home: widget,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          themeMode: themeMode,
        ),
      ),
    );
  }
}

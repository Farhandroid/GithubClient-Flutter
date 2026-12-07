import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/app_semantics_locale.dart';
import 'package:github_client_flutter/app/router/app_router.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final isBoldText = MediaQuery.boldTextOf(context);

    return MaterialApp.router(
      builder: (context, child) => AppSemanticsLocale(child: child!),
      darkTheme: AppTheme.dark(isBoldText: isBoldText),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      onGenerateTitle: (context) => context.l10n.appTitle,
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(isBoldText: isBoldText),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('context.l10n returns AppLocalizations', (tester) async {
    late AppLocalizations resolved;

    await tester.pumpApp(
      Builder(
        builder: (context) {
          resolved = context.l10n;
          return const SizedBox.shrink();
        },
      ),
    );

    expect(resolved, isA<AppLocalizations>());
    expect(resolved.appTitle, 'GitHub Client');
  });
}

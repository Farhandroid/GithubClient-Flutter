import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('loading announces once and hides the skeleton', (tester) async {
    await tester.pumpApp(const StateMessage.loading());

    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.getSemantics(find.byType(StateMessage)), isSemantics());
  });

  testWidgets('empty shows the message and no action', (tester) async {
    await tester.pumpApp(StateMessage.empty(message: l10n.userListEmpty));

    expect(find.byIcon(Icons.book_rounded), findsOneWidget);
    expect(find.text(l10n.userListEmpty), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('error is a live region and retries', (tester) async {
    var retried = false;
    await tester.pumpApp(
      StateMessage.error(
        message: l10n.userListLoadError,
        onRetry: () => retried = true,
      ),
    );

    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    expect(find.text(l10n.userListLoadError), findsOneWidget);
    expect(
      tester.getSemantics(find.text(l10n.userListLoadError)),
      isSemantics(isLiveRegion: true),
    );

    await tester.tap(find.text(l10n.commonTryAgain));
    expect(retried, isTrue);
  });

  testWidgets('rate limit keeps try again disabled', (tester) async {
    await tester.pumpApp(
      StateMessage.rateLimit(message: l10n.stateRateLimitMessage(12)),
    );

    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('offline banner is a live region', (tester) async {
    await tester.pumpApp(
      StateMessage.offline(message: l10n.stateOfflineBanner),
    );

    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    expect(find.text(l10n.stateOfflineBanner), findsOneWidget);
    expect(
      tester.getSemantics(find.text(l10n.stateOfflineBanner)),
      isSemantics(isLiveRegion: true),
    );
    expect(find.byType(FilledButton), findsNothing);
  });
}

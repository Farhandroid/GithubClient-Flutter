import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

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

  testWidgets('error without a retry shows no try again', (tester) async {
    await tester.pumpApp(StateMessage.error(message: l10n.userListLoadError));

    expect(find.text(l10n.userListLoadError), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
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

  testWidgets('scrolls to try again when large text overflows a short box', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var retried = false;

    await tester.pumpApp(
      Center(
        child: SizedBox(
          height: 200,
          child: StateMessage.error(
            message: l10n.userListLoadError,
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    expect(retried, isTrue);
  });

  testWidgets('stays centered in a box it fits', (tester) async {
    await tester.pumpApp(
      Center(
        child: SizedBox(
          height: 600,
          child: StateMessage.empty(message: l10n.userListEmpty),
        ),
      ),
    );

    final box = tester.getRect(find.byType(SizedBox).first);
    final column = tester.getRect(
      find.descendant(
        of: find.byType(StateMessage),
        matching: find.byType(Column),
      ),
    );
    expect(column.center.dy, moreOrLessEquals(box.center.dy, epsilon: 1));
  });

  testWidgets('keeps its natural height inside a scroll view', (tester) async {
    await tester.pumpApp(
      CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: StateMessage.empty(message: l10n.userListEmpty),
          ),
        ],
      ),
    );

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(
      tester.getSize(find.byType(StateMessage)).height,
      lessThan(tester.view.physicalSize.height / tester.view.devicePixelRatio),
    );
  });
}

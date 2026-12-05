import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/widgets/state_announcement.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget announcement(String message, {Key? key}) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: StateAnnouncement(
        key: key,
        message: message,
        child: Text(message),
      ),
    );
  }

  void supportAnnouncements(WidgetTester tester, {required bool isSupported}) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(supportsAnnounce: isSupported);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  bool isLiveRegion(WidgetTester tester, String label) {
    return tester
        .getSemantics(find.bySemanticsLabel(label))
        .flagsCollection
        .isLiveRegion;
  }

  group('where announcements are supported (iOS)', () {
    testWidgets('announces the message once, after it appears', (tester) async {
      supportAnnouncements(tester, isSupported: true);

      await tester.pumpWidget(announcement('Try again in 5 minutes.'));

      expect(tester.takeAnnouncements(), [
        isAccessibilityAnnouncement('Try again in 5 minutes.'),
      ]);
      expect(isLiveRegion(tester, 'Try again in 5 minutes.'), isFalse);

      await tester.pumpWidget(announcement('Try again in 4 minutes.'));
      await tester.pump();

      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('announces again for a new key', (tester) async {
      supportAnnouncements(tester, isSupported: true);
      await tester.pumpWidget(
        announcement('Try again in 1 minute.', key: const ValueKey(false)),
      );
      tester.takeAnnouncements();

      await tester.pumpWidget(
        announcement('You can try again now.', key: const ValueKey(true)),
      );
      await tester.pump();

      expect(tester.takeAnnouncements(), [
        isAccessibilityAnnouncement('You can try again now.'),
      ]);
    });
  });

  group('where announcements are not supported (Android)', () {
    testWidgets('is a live region and announces nothing itself', (
      tester,
    ) async {
      supportAnnouncements(tester, isSupported: false);
      await tester.pumpWidget(announcement('No users to show.'));

      expect(isLiveRegion(tester, 'No users to show.'), isTrue);
      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('stops being a live region once the message changes', (
      tester,
    ) async {
      supportAnnouncements(tester, isSupported: false);
      await tester.pumpWidget(announcement('Try again in 5 minutes.'));
      await tester.pumpWidget(announcement('Try again in 4 minutes.'));

      expect(isLiveRegion(tester, 'Try again in 4 minutes.'), isFalse);
    });
  });
}

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/format/minutes_until_reset.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('ticks once a minute and stops when the reset passes', () {
    fakeAsync((async) {
      final start = DateTime.utc(2026, 6, 15, 12);
      var now = start;
      final resetAt = start.add(const Duration(minutes: 2));
      var minutes = minutesUntilReset(resetAt, now);

      void schedule() {
        final delay = rateLimitTickDelay(resetAt, now);
        if (delay == null) {
          return;
        }
        Timer(delay, () {
          now = now.add(delay);
          minutes = minutesUntilReset(resetAt, now);
          schedule();
        });
      }

      schedule();
      expect(minutes, 2);
      expect(async.pendingTimers, hasLength(1));

      async.elapse(const Duration(minutes: 1));
      expect(minutes, 1);
      expect(async.pendingTimers, hasLength(1));

      async.elapse(const Duration(minutes: 1));
      expect(minutes, 0);
      expect(async.pendingTimers, isEmpty);
    });
  });

  testWidgets('reschedules when the reset time changes', (tester) async {
    var now = DateTime.utc(2026, 6, 15, 12);

    await tester.pumpApp(
      _ResetHost(now: () => now),
      overrides: [clockProvider.overrideWithValue(() => now)],
    );

    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('change'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);

    now = now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 30));

    expect(find.text('0'), findsOneWidget);
  });

  test('does not start a timer when the reset has passed', () {
    fakeAsync((async) {
      final now = DateTime.utc(2026, 6, 15, 12);
      expect(rateLimitTickDelay(now, now), isNull);
      expect(
        rateLimitTickDelay(now.subtract(const Duration(seconds: 1)), now),
        isNull,
      );
      expect(async.pendingTimers, isEmpty);
    });
  });
}

class _ResetHost extends StatefulWidget {
  const new({required this.now});

  final DateTime Function() now;

  @override
  State<_ResetHost> createState() => _ResetHostState();
}

class _ResetHostState extends State<_ResetHost> {
  late DateTime _resetAt = widget.now().add(const Duration(minutes: 3));

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RateLimitRecovery(
          resetAt: _resetAt,
          builder: (context, minutes, canRetry) => Text('$minutes'),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _resetAt = widget.now().add(const Duration(seconds: 30));
            });
          },
          child: const Text('change'),
        ),
      ],
    );
  }
}

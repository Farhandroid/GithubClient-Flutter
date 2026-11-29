import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/format/minutes_until_reset.dart';
import 'package:material_ui/material_ui.dart';

/// How long to wait before the next countdown update.
///
/// Null when [resetAt] has passed, so no timer is started.
Duration? rateLimitTickDelay(DateTime resetAt, DateTime now) {
  final remaining = resetAt.difference(now);
  if (remaining <= Duration.zero) {
    return null;
  }
  if (remaining < const Duration(minutes: 1)) {
    return remaining;
  }
  return const Duration(minutes: 1);
}

/// Builds the rate-limit message and keeps it current until [resetAt].
///
/// One timer runs while the reset is still in the future. It is cancelled
/// when this widget is disposed, and it is never started once the reset
/// has passed.
final class RateLimitRecovery extends ConsumerStatefulWidget {
  const new({required this.resetAt, required this.builder, super.key});

  final DateTime resetAt;
  final Widget Function(BuildContext context, int minutes, bool canRetry)
  builder;

  @override
  ConsumerState<RateLimitRecovery> createState() => _RateLimitRecoveryState();
}

final class _RateLimitRecoveryState extends ConsumerState<RateLimitRecovery> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(RateLimitRecovery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetAt != widget.resetAt) {
      _timer?.cancel();
      _schedule();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = minutesUntilReset(
      widget.resetAt,
      ref.watch(clockProvider)(),
    );
    return widget.builder(context, minutes, minutes == 0);
  }

  void _schedule() {
    final delay = rateLimitTickDelay(widget.resetAt, ref.read(clockProvider)());
    if (delay == null) {
      return;
    }
    _timer = Timer(delay, () {
      if (!mounted) {
        return;
      }
      setState(_schedule);
    });
  }
}

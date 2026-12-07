import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Tells screen readers about [message] once, when this widget appears.
///
/// [child] shows [message]. Where the platform supports announcements (iOS),
/// [message] is announced after the first frame. Android has deprecated
/// announcements, so there [child] is a live region until [message] first
/// changes: a countdown in [message] is not spoken on every tick.
///
/// Give it a new key to announce a new state again.
final class StateAnnouncement extends StatefulWidget {
  const new({required this.message, required this.child, super.key});

  final String message;
  final Widget child;

  @override
  State<StateAnnouncement> createState() => _StateAnnouncementState();
}

final class _StateAnnouncementState extends State<StateAnnouncement> {
  late final String _firstMessage;

  @override
  void initState() {
    super.initState();
    _firstMessage = widget.message;
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  @override
  Widget build(BuildContext context) {
    final isLiveRegion =
        !MediaQuery.supportsAnnounceOf(context) &&
        widget.message == _firstMessage;
    return Semantics(liveRegion: isLiveRegion, child: widget.child);
  }

  void _announce() {
    if (!mounted || !MediaQuery.supportsAnnounceOf(context)) {
      return;
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.message,
        Directionality.of(context),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/format/part_of_day.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Greeting for the time of day above the large "People" title.
///
/// Reads the clock again when the app returns to the foreground, so a list
/// opened in the morning does not still say "Good morning" in the evening.
final class UserListHeader extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UserListHeader> createState() => _UserListHeaderState();
}

final class _UserListHeaderState extends ConsumerState<UserListHeader> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final period = PartOfDay.of(ref.watch(clockProvider)());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greeting(context.l10n, period),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          namesRoute: true,
          child: Text(
            context.l10n.userListTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  String _greeting(AppLocalizations l10n, PartOfDay period) {
    return switch (period) {
      PartOfDay.morning => l10n.userListGreetingMorning,
      PartOfDay.afternoon => l10n.userListGreetingAfternoon,
      PartOfDay.evening => l10n.userListGreetingEvening,
    };
  }
}

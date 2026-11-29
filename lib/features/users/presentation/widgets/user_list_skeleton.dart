import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const _rowCount = 6;

/// Six rows shaped like the user list cards. Not scrollable: the screen
/// places it inside its own scroll view, under the header.
final class UserListSkeleton extends StatelessWidget {
  const new({this.columns = 1, super.key});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.commonLoading,
      child: ExcludeSemantics(
        child: Shimmer(
          child: Column(
            children: [
              for (var index = 0; index < _rowCount; index++)
                UserListSkeletonRow(columns: columns),
            ],
          ),
        ),
      ),
    );
  }
}

final class UserListSkeletonRow extends StatelessWidget {
  const new({this.columns = 1, super.key});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var column = 0; column < columns; column++) ...[
            if (column > 0) const SizedBox(width: AppSpacing.sm),
            const Expanded(child: _UserListSkeletonCell()),
          ],
        ],
      ),
    );
  }
}

final class _UserListSkeletonCell extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          SkeletonBox(
            height: AppSizes.avatarList,
            width: AppSizes.avatarList,
            radius: AppRadius.sm,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.55,
              child: SkeletonBox(height: AppSpacing.lg),
            ),
          ),
        ],
      ),
    );
  }
}

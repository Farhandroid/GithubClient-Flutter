import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const _rowCount = 6;

final class UserListSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    final columns = window == WindowSizeClass.expanded ? 2 : 1;
    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;
    final list = ListView.builder(
      itemCount: _rowCount,
      padding: EdgeInsets.all(padding),
      itemBuilder: (context, index) => UserListSkeletonRow(columns: columns),
    );
    final body = window == WindowSizeClass.medium
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: list,
            ),
          )
        : list;

    return Semantics(
      label: context.l10n.commonLoading,
      child: ExcludeSemantics(child: Shimmer(child: body)),
    );
  }
}

final class UserListSkeletonRow extends StatelessWidget {
  const new({this.columns = 1, super.key});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < columns; column++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: column == 0 ? 0 : AppSpacing.lg),
              child: const _UserListSkeletonCell(),
            ),
          ),
      ],
    );
  }
}

final class _UserListSkeletonCell extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          SkeletonCircle(size: AppSizes.avatarList),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.55,
                  child: SkeletonBox(height: AppSpacing.md),
                ),
                SizedBox(height: AppSpacing.sm),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.35,
                  child: SkeletonBox(height: AppSpacing.sm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

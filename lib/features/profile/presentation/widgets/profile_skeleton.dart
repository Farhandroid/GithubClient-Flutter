import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const profileSkeletonHeaderKey = Key('profile-skeleton-header');
const profileSkeletonCardsKey = Key('profile-skeleton-cards');

final class ProfileSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;
    const header = _ProfileSkeletonHeader();
    const cards = _ProfileSkeletonCards();
    final Widget body;
    if (window == WindowSizeClass.expanded) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: header,
            ),
          ),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: cards,
            ),
          ),
        ],
      );
    } else {
      body = SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [header, cards],
        ),
      );
    }
    final framed = window == WindowSizeClass.medium
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: body,
            ),
          )
        : body;

    return Semantics(
      label: context.l10n.commonLoading,
      child: ExcludeSemantics(child: Shimmer(child: framed)),
    );
  }
}

final class _ProfileSkeletonHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: profileSkeletonHeaderKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCircle(size: AppSizes.avatarProfile),
        SizedBox(height: AppSpacing.lg),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.55,
          child: SkeletonBox(height: AppSpacing.xl),
        ),
        SizedBox(height: AppSpacing.xs),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.35,
          child: SkeletonBox(height: AppSpacing.md),
        ),
        SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            SkeletonBox(width: AppSpacing.xxl * 2, height: AppSpacing.xl),
            SkeletonBox(width: AppSpacing.xxl * 2, height: AppSpacing.xl),
            SkeletonBox(width: AppSpacing.xxl * 3, height: AppSpacing.xl),
          ],
        ),
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

final class _ProfileSkeletonCards extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: profileSkeletonCardsKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < 4; index++)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.45,
                  child: SkeletonBox(height: AppSpacing.lg),
                ),
                SizedBox(height: AppSpacing.sm),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.9,
                  child: SkeletonBox(height: AppSpacing.sm),
                ),
                SizedBox(height: AppSpacing.xs),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.6,
                  child: SkeletonBox(height: AppSpacing.sm),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

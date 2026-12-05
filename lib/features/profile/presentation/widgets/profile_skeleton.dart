import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const profileSkeletonHeaderKey = Key('profile-skeleton-header');
const profileSkeletonCardsKey = Key('profile-skeleton-cards');
const profileSkeletonStatsKey = Key('profile-skeleton-stats');

/// The profile's loading state. Its label also names the route, because
/// the profile name that names it later is not known yet.
final class ProfileSkeleton extends StatelessWidget {
  const new({required this.login, super.key});

  final String login;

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
      label: context.l10n.profileLoading(login),
      namesRoute: true,
      child: ExcludeSemantics(child: Shimmer(child: framed)),
    );
  }
}

final class _ProfileSkeletonHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      key: profileSkeletonHeaderKey,
      width: double.infinity,
      child: Column(
        children: [
          SkeletonBox(
            height: AppSizes.avatarProfile,
            width: AppSizes.avatarProfile,
            radius: AppRadius.xl,
          ),
          SizedBox(height: AppSpacing.xl),
          FractionallySizedBox(
            widthFactor: 0.55,
            child: SkeletonBox(height: AppSpacing.xxl),
          ),
          SizedBox(height: AppSpacing.sm),
          FractionallySizedBox(
            widthFactor: 0.35,
            child: SkeletonBox(height: AppSpacing.md),
          ),
          SizedBox(height: AppSpacing.xl),
          SkeletonBox(
            key: profileSkeletonStatsKey,
            height: AppSpacing.xxl * 3,
            width: double.infinity,
            radius: AppRadius.lg,
          ),
          SizedBox(height: AppSpacing.xl),
        ],
      ),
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
        const FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.4,
          child: SkeletonBox(height: AppSpacing.lg),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var index = 0; index < 4; index++)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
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

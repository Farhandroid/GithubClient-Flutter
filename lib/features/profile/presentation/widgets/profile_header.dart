import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_shadows.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/format/compact_count.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:material_ui/material_ui.dart';

const profileStatsKey = Key('profile-stats');

final class ProfileHeader extends StatelessWidget {
  const new({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = profile.name;
    final bio = profile.bio;
    final title = name == null || name.isEmpty ? profile.login : name;
    final textScaler = MediaQuery.textScalerOf(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          _RingedAvatar(profile: profile),
          const SizedBox(height: AppSpacing.xl),
          // The screen has no app bar, so the name is its top heading and
          // the name screen readers announce for the route.
          Semantics(
            header: true,
            namesRoute: true,
            child: Text(
              title,
              maxLines: AppTextLines.name(textScaler),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '@${profile.login}',
            maxLines: AppTextLines.name(textScaler),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.extension<AppTextStyles>()?.monoSmall,
          ),
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              bio,
              maxLines: AppTextLines.longText(textScaler),
              overflow: AppTextLines.longTextOverflow(textScaler),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _StatsCard(profile: profile),
        ],
      ),
    );
  }
}

final class _RingedAvatar extends StatelessWidget {
  const new({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl + AppSizes.avatarRing),
        boxShadow: AppShadows.card(theme.extension<AppColors>()!.cardShadow),
        color: theme.colorScheme.surfaceContainerLow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.avatarRing),
        child: ExcludeSemantics(
          child: UserAvatar(
            imageUrl: profile.avatarUrl,
            login: profile.login,
            radius: AppRadius.xl,
            size: AppSizes.avatarProfile,
          ),
        ),
      ),
    );
  }
}

/// Followers, following and repos side by side; stacked when the text is
/// too large for three columns.
final class _StatsCard extends StatelessWidget {
  const new({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stats = [
      _Stat(
        compact: compactCount(profile.followers),
        caption: l10n.profileStatFollowers,
        semanticsLabel: l10n.profileFollowers(profile.followers),
      ),
      _Stat(
        compact: compactCount(profile.following),
        caption: l10n.profileStatFollowing,
        semanticsLabel: l10n.profileFollowing(profile.following),
      ),
      _Stat(
        compact: compactCount(profile.publicRepos),
        caption: l10n.profileStatRepositories,
        semanticsLabel: l10n.profileRepositories(profile.publicRepos),
      ),
    ];
    final minRowWidth = MediaQuery.textScalerOf(context)
        .scale(AppSizes.statRowMinWidth);

    return SurfaceCard(
      key: profileStatsKey,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xl,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= minRowWidth) {
            return IntrinsicHeight(
              child: Row(
                children: [
                  for (var index = 0; index < stats.length; index++) ...[
                    if (index > 0) const VerticalDivider(),
                    Expanded(child: stats[index]),
                  ],
                ],
              ),
            );
          }
          return Column(
            children: [
              for (var index = 0; index < stats.length; index++) ...[
                if (index > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Divider(),
                  ),
                stats[index],
              ],
            ],
          );
        },
      ),
    );
  }
}

final class _Stat extends StatelessWidget {
  const new({
    required this.compact,
    required this.caption,
    required this.semanticsLabel,
  });

  final String compact;
  final String caption;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Column(
          children: [
            Text(
              compact,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: theme.extension<AppTextStyles>()?.statValue,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

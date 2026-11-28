import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/format/compact_count.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

final class ProfileHeader extends ConsumerWidget {
  const new({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final name = profile.name;
    final bio = profile.bio;
    final title = name == null || name.isEmpty ? profile.login : name;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: l10n.profileAvatarSemantics(profile.login),
            child: _Avatar(profile: profile, cache: ref),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '@${profile.login}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.extension<AppTextStyles>()?.monoSmall,
          ),
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              bio,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              _Stat(
                icon: Icons.people_rounded,
                compact: compactCount(profile.followers),
                label: l10n.profileFollowers(profile.followers),
              ),
              _Stat(
                icon: Icons.person_add_rounded,
                compact: compactCount(profile.following),
                label: l10n.profileFollowing(profile.following),
              ),
              _Stat(
                icon: Icons.book_rounded,
                compact: compactCount(profile.publicRepos),
                label: l10n.profileRepositories(profile.publicRepos),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _Avatar extends StatelessWidget {
  const new({required this.profile, required this.cache});

  final UserProfile profile;
  final WidgetRef cache;

  @override
  Widget build(BuildContext context) {
    final fallback = _Letter(login: profile.login);
    return SizedBox.square(
      dimension: AppSizes.avatarProfile,
      child: ClipOval(
        child: CachedNetworkImage(
          cacheManager: cache.watch(userAvatarCacheManagerProvider),
          errorWidget: (_, _, _) => fallback,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          fit: BoxFit.cover,
          imageUrl: profile.avatarUrl,
          placeholder: (_, _) => fallback,
        ),
      ),
    );
  }
}

final class _Letter extends StatelessWidget {
  const new({required this.login});

  final String login;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letter = login.isEmpty ? '' : login[0].toUpperCase();
    return ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          letter,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

final class _Stat extends StatelessWidget {
  const new({required this.icon, required this.compact, required this.label});

  final IconData icon;
  final String compact;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: theme.colorScheme.onSurfaceVariant,
              size: AppSizes.iconSmall,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(compact, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

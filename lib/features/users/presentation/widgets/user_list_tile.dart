import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

const double _rowMinHeight =
    AppSpacing.lg + AppSizes.avatarList + AppSpacing.lg;

final class UserListTile extends StatelessWidget {
  const new({required this.user, this.onTap, super.key});

  final User user;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = onTap == null
        ? user.login
        : context.l10n.userListTileSemantics(user.login);

    return Semantics(
      button: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _rowMinHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      _Avatar(user: user),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Text(
                          user.login,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      if (onTap != null)
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                          size: AppSizes.icon,
                        ),
                    ],
                  ),
                ),
              ),
              const Divider(indent: _rowMinHeight),
            ],
          ),
        ),
      ),
    );
  }
}

final class _Avatar extends ConsumerWidget {
  const new({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = _LetterFallback(login: user.login);

    return SizedBox.square(
      dimension: AppSizes.avatarList,
      child: ClipOval(
        child: CachedNetworkImage(
          cacheManager: ref.watch(userAvatarCacheManagerProvider),
          errorWidget: (_, _, _) => fallback,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          fit: BoxFit.cover,
          height: AppSizes.avatarList,
          imageUrl: user.avatarUrl,
          placeholder: (_, _) => fallback,
          width: AppSizes.avatarList,
        ),
      ),
    );
  }
}

final class _LetterFallback extends StatelessWidget {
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

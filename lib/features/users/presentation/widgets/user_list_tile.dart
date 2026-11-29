import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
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
                      UserAvatar(
                        imageUrl: user.avatarUrl,
                        login: user.login,
                        size: AppSizes.avatarList,
                      ),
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

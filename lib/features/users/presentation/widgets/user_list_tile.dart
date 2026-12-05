import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:material_ui/material_ui.dart';

final class UserListTile extends StatelessWidget {
  const new({required this.user, this.onTap, super.key});

  final User user;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = onTap == null
        ? user.login
        : context.l10n.userListTileSemantics(user.login);

    // The card's InkWell is inside ExcludeSemantics, so the tap action is
    // given to this node; without it a screen reader announces a button
    // that cannot be activated.
    return Semantics(
      button: onTap != null,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SurfaceCard(
          onTap: onTap,
          radius: AppRadius.md,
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
                radius: AppRadius.sm,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  user.login,
                  maxLines: AppTextLines.name(MediaQuery.textScalerOf(context)),
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: AppSpacing.sm),
                const _RowArrow(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _RowArrow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: AppSizes.rowArrow,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.arrow_forward_rounded,
          color: scheme.onPrimaryContainer,
          size: AppSizes.iconSmall,
        ),
      ),
    );
  }
}

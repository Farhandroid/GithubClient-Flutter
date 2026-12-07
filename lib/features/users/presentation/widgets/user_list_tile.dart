import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/row_arrow.dart';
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
    final textScaler = MediaQuery.textScalerOf(context);
    final label = onTap == null
        ? user.login
        : context.l10n.userListTileSemantics(user.login);
    final avatar = UserAvatar(
      imageUrl: user.avatarUrl,
      login: user.login,
      size: AppSizes.avatarList,
      radius: AppRadius.sm,
    );
    final login = Text(
      user.login,
      maxLines: AppTextLines.name(textScaler),
      overflow: AppTextLines.nameOverflow(textScaler),
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );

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
          child: AppTextLines.isStackedLayout(textScaler)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        avatar,
                        const Spacer(),
                        if (onTap != null) const RowArrow(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    login,
                  ],
                )
              : Row(
                  children: [
                    avatar,
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: login),
                    if (onTap != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const RowArrow(),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

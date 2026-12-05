import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/format/compact_count.dart';
import 'package:github_client_flutter/core/format/relative_time.dart';
import 'package:github_client_flutter/core/widgets/focus_ring.dart';
import 'package:github_client_flutter/core/widgets/row_arrow.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One repository row inside the profile's grouped repositories card. The
/// group draws the surface and shadow; the row draws its content, its
/// ripple (clipped to [borderRadius]) and, unless it is last, a divider.
final class RepoCard extends ConsumerWidget {
  const new({
    required this.repository,
    this.onTap,
    this.borderRadius = BorderRadius.zero,
    this.showDivider = false,
    super.key,
  });

  final Repository repository;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final bool showDivider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final description = repository.description;
    final language = repository.language;
    final metaStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final updated = relativeUpdateLabel(
      l10n,
      repository.updatedAt,
      ref.watch(clockProvider)(),
    );

    return Semantics(
      button: onTap != null,
      label: _semantics(l10n, updated),
      child: FocusRing(
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.tapTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.lg,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  repository.name,
                                  maxLines: AppTextLines.name(textScaler),
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                if (description != null &&
                                    description.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    description,
                                    maxLines: AppTextLines.longText(textScaler),
                                    overflow: AppTextLines.longTextOverflow(
                                      textScaler,
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.md,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    if (language != null && language.isNotEmpty)
                                      Text(language, style: metaStyle),
                                    Text(updated, style: metaStyle),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: theme.extension<AppColors>()?.star,
                                size: AppSizes.iconSmall,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                compactCount(repository.stars),
                                style: theme
                                    .extension<AppTextStyles>()
                                    ?.monoLabel,
                              ),
                            ],
                          ),
                          if (onTap != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            const RowArrow(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (showDivider)
                    const Divider(
                      indent: AppSpacing.xl,
                      endIndent: AppSpacing.xl,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _semantics(AppLocalizations l10n, String updated) {
    final description = _withoutFinalPeriod(repository.description ?? '');
    final language = repository.language;
    final hasDescription = description.isNotEmpty;
    final hasLanguage = language != null && language.isNotEmpty;
    final name = repository.name;
    final stars = repository.stars;
    if (onTap == null) {
      if (hasDescription && hasLanguage) {
        return l10n.repoCardReadOnlySemantics(
          name,
          description,
          stars,
          language,
          updated,
        );
      }
      if (hasDescription) {
        return l10n.repoCardReadOnlySemanticsNoLanguage(
          name,
          description,
          stars,
          updated,
        );
      }
      if (hasLanguage) {
        return l10n.repoCardReadOnlySemanticsNoDescription(
          name,
          stars,
          language,
          updated,
        );
      }
      return l10n.repoCardReadOnlySemanticsNameOnly(name, stars, updated);
    }
    if (hasDescription && hasLanguage) {
      return l10n.repoCardSemantics(
        name,
        description,
        stars,
        language,
        updated,
      );
    }
    if (hasDescription) {
      return l10n.repoCardSemanticsNoLanguage(
        name,
        description,
        stars,
        updated,
      );
    }
    if (hasLanguage) {
      return l10n.repoCardSemanticsNoDescription(
        name,
        stars,
        language,
        updated,
      );
    }
    return l10n.repoCardSemanticsNameOnly(name, stars, updated);
  }

  /// The label puts its own punctuation after the description, so a final
  /// period would be read twice ("parser.,").
  static String _withoutFinalPeriod(String description) {
    return description.trim().replaceFirst(RegExp(r'\.+$'), '');
  }
}

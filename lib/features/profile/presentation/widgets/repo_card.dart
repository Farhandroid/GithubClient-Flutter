import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/format/compact_count.dart';
import 'package:github_client_flutter/core/format/relative_time.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

final class RepoCard extends ConsumerWidget {
  const new({required this.repository, this.onTap, super.key});

  final Repository repository;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final description = repository.description;
    final language = repository.language;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        button: onTap != null,
        label: _semantics(l10n),
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      repository.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    if (description != null && description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (language != null && language.isNotEmpty)
                          Text(language, style: theme.textTheme.bodySmall),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: theme.extension<AppColors>()?.accent,
                              size: AppSizes.iconSmall,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              compactCount(repository.stars),
                              style: theme.textTheme.labelMedium,
                            ),
                          ],
                        ),
                        Text(
                          relativeUpdateLabel(
                            l10n,
                            repository.updatedAt,
                            ref.watch(clockProvider)(),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _semantics(AppLocalizations l10n) {
    final description = repository.description;
    final language = repository.language;
    final hasDescription = description != null && description.isNotEmpty;
    final hasLanguage = language != null && language.isNotEmpty;
    if (onTap == null) {
      if (hasDescription && hasLanguage) {
        return l10n.repoCardReadOnlySemantics(
          repository.name,
          description,
          repository.stars,
          language,
        );
      }
      if (hasDescription) {
        return l10n.repoCardReadOnlySemanticsNoLanguage(
          repository.name,
          description,
          repository.stars,
        );
      }
      if (hasLanguage) {
        return l10n.repoCardReadOnlySemanticsNoDescription(
          repository.name,
          repository.stars,
          language,
        );
      }
      return l10n.repoCardReadOnlySemanticsNameOnly(
        repository.name,
        repository.stars,
      );
    }
    if (hasDescription && hasLanguage) {
      return l10n.repoCardSemantics(
        repository.name,
        description,
        repository.stars,
        language,
      );
    }
    if (hasDescription) {
      return l10n.repoCardSemanticsNoLanguage(
        repository.name,
        description,
        repository.stars,
      );
    }
    if (hasLanguage) {
      return l10n.repoCardSemanticsNoDescription(
        repository.name,
        repository.stars,
        language,
      );
    }
    return l10n.repoCardSemanticsNameOnly(repository.name, repository.stars);
  }
}

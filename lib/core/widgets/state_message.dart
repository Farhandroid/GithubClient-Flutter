// Named constructors must keep the type; `const .name` does not parse.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/state_announcement.dart';
import 'package:material_ui/material_ui.dart';

const _contentMaxWidth = 320.0;

enum _Variant { empty, error, rateLimit, offline }

final class StateMessage extends StatelessWidget {
  const StateMessage.empty({super.key, required this.message})
    : _variant = _Variant.empty,
      onRetry = null;

  const StateMessage.error({super.key, required this.message, this.onRetry})
    : _variant = _Variant.error;

  const StateMessage.rateLimit({super.key, required this.message, this.onRetry})
    : _variant = _Variant.rateLimit;

  const StateMessage.offline({super.key, required this.message})
    : _variant = _Variant.offline,
      onRetry = null;

  final _Variant _variant;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (_variant) {
      _Variant.offline => _OfflineBanner(message: message!),
      _ => _Centered(variant: _variant, message: message!, onRetry: onRetry),
    };
  }
}

final class _Centered extends StatelessWidget {
  const new({
    required this.variant,
    required this.message,
    required this.onRetry,
  });

  final _Variant variant;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isError = variant == _Variant.error;
    final isRateLimit = variant == _Variant.rateLimit;
    final showsRetry = isRateLimit || (isError && onRetry != null);
    final icon = switch (variant) {
      _Variant.empty => Icons.book_rounded,
      _Variant.error => Icons.error_rounded,
      _Variant.rateLimit => Icons.schedule_rounded,
      _ => Icons.book_rounded,
    };
    final iconColor = isError || isRateLimit
        ? scheme.error
        : scheme.onSurfaceVariant;

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: AppSizes.tapTarget),
              const SizedBox(height: AppSpacing.lg),
              // A rate limit that becomes retryable is a new state to
              // announce; the countdown before it is not.
              StateAnnouncement(
                key: ValueKey(onRetry == null),
                message: message,
                child: Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (showsRetry) ...[
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: onRetry,
                  child: Text(context.l10n.commonTryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    // Fills a bounded height (profile, repository) and scrolls when large
    // text makes it taller; inside a scroll view (user list) it keeps its
    // natural height.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) {
          return content;
        }
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: content,
          ),
        );
      },
    );
  }
}

final class _OfflineBanner extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            color: scheme.errorContainer,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.cloud_off_rounded,
                    color: scheme.onErrorContainer,
                    size: AppSizes.icon,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: StateAnnouncement(
                    message: message,
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:material_ui/material_ui.dart';

const _contentMaxWidth = 320.0;
const _skeletonCount = 6;

enum _Variant { loading, empty, error, rateLimit, offline }

final class StateMessage extends StatelessWidget {
  // Named constructors cannot drop the type name; the lint's rewrite does
  // not parse.
  // ignore: unnecessary_type_name_in_constructor
  const StateMessage.loading({super.key})
    : _variant = _Variant.loading,
      message = null,
      onRetry = null;

  // Named constructors cannot drop the type name; the lint's rewrite does
  // not parse.
  // ignore: unnecessary_type_name_in_constructor
  const StateMessage.empty({super.key, required this.message})
    : _variant = _Variant.empty,
      onRetry = null;

  // Named constructors cannot drop the type name; the lint's rewrite does
  // not parse.
  // ignore: unnecessary_type_name_in_constructor
  const StateMessage.error({
    super.key,
    required this.message,
    required this.onRetry,
  }) : _variant = _Variant.error;

  // Named constructors cannot drop the type name; the lint's rewrite does
  // not parse.
  // ignore: unnecessary_type_name_in_constructor
  const StateMessage.rateLimit({super.key, required this.message})
    : _variant = _Variant.rateLimit,
      onRetry = null;

  // Named constructors cannot drop the type name; the lint's rewrite does
  // not parse.
  // ignore: unnecessary_type_name_in_constructor
  const StateMessage.offline({super.key, required this.message})
    : _variant = _Variant.offline,
      onRetry = null;

  final _Variant _variant;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (_variant) {
      _Variant.loading => const _Loading(),
      _Variant.offline => _OfflineBanner(message: message!),
      _ => _Centered(variant: _variant, message: message!, onRetry: onRetry),
    };
  }
}

final class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return Semantics(
      label: context.l10n.commonLoading,
      child: ExcludeSemantics(
        child: ListView.builder(
          itemCount: _skeletonCount,
          itemBuilder: (context, index) => _SkeletonRow(color: color),
        ),
      ),
    );
  }
}

final class _SkeletonRow extends StatelessWidget {
  const new({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          _Bone(color: color, size: AppSizes.avatarList, isCircle: true),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(color: color, height: AppSpacing.md),
                const SizedBox(height: AppSpacing.sm),
                _Bone(color: color, height: AppSpacing.sm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _Bone extends StatelessWidget {
  const new({
    required this.color,
    this.size,
    this.height,
    this.isCircle = false,
  });

  final Color color;
  final double? size;
  final double? height;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: isCircle ? null : BorderRadius.circular(AppRadius.xs),
        color: color,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: SizedBox(height: size ?? height, width: size),
    );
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
    final icon = switch (variant) {
      _Variant.empty => Icons.book_rounded,
      _Variant.error => Icons.error_rounded,
      _Variant.rateLimit => Icons.schedule_rounded,
      _ => Icons.book_rounded,
    };
    final iconColor = isError || isRateLimit
        ? scheme.error
        : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: AppSizes.tapTarget),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                liveRegion: isError,
                child: Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (isError || isRateLimit) ...[
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: isRateLimit ? null : onRetry,
                  child: Text(context.l10n.commonTryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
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
                  child: Semantics(
                    liveRegion: true,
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

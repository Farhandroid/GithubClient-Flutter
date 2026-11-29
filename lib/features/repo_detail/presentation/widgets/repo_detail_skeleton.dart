import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

const _lineWidths = <double>[0.92, 0.8, 0.7, 0.88, 0.55, 0.76, 0.64, 0.4];

final class RepoDetailSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.commonLoading,
      child: const ExcludeSemantics(
        child: Shimmer(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.62,
                  child: SkeletonBox(height: AppSpacing.xl),
                ),
                SizedBox(height: AppSpacing.sm),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.84,
                  child: SkeletonBox(height: AppSpacing.md),
                ),
                SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SkeletonBox(
                      width: AppSpacing.xxl * 2,
                      height: AppSpacing.xl,
                    ),
                    SkeletonBox(
                      width: AppSpacing.xxl * 3,
                      height: AppSpacing.xl,
                    ),
                    SkeletonBox(
                      width: AppSpacing.xxl * 2,
                      height: AppSpacing.xl,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl),
                _RepoDetailLines(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _RepoDetailLines extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final width in _lineWidths) ...[
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: width,
            child: const SkeletonBox(height: AppSpacing.sm),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

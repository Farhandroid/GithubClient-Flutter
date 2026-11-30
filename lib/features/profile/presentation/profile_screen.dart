import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_shadows.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/user_profile_notifier.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_header.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_skeleton.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const new({required this.login, super.key});

  final String login;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(userProfileProvider(login));
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: PageBackdrop(
        glowAlignment: window == WindowSizeClass.expanded
            ? AlignmentDirectional.topStart
            : Alignment.topCenter,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (Navigator.of(context).canPop()) const _BackButton(),
              Expanded(
                child: details.when(
                  data: (value) => _ProfileBody(
                    login: login,
                    profile: value.profile,
                    repositories: value.repositories,
                    mayHaveMoreRepositories: value.mayHaveMoreRepositories,
                  ),
                  error: (error, _) =>
                      _ProfileError(login: login, error: error),
                  loading: () => const ProfileSkeleton(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _BackButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Tooltip(
        message: MaterialLocalizations.of(context).backButtonTooltip,
        child: Semantics(
          button: true,
          child: SurfaceCard(
            radius: AppRadius.md,
            onTap: () => Navigator.of(context).maybePop(),
            child: SizedBox.square(
              dimension: AppSizes.tapTarget,
              child: Icon(
                Icons.chevron_left_rounded,
                color: theme.colorScheme.onSurface,
                size: AppSizes.icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ProfileError extends ConsumerWidget {
  const new({required this.login, required this.error});

  final String login;
  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = error;
    if (failure is NotFoundFailure) {
      return StateMessage.empty(message: context.l10n.profileNotFound(login));
    }
    void retry() {
      unawaited(ref.read(userProfileProvider(login).notifier).retry());
    }

    if (failure is RateLimitedFailure) {
      return RateLimitRecovery(
        resetAt: failure.resetAt,
        builder: (context, minutes, canRetry) {
          return StateMessage.rateLimit(
            message: canRetry
                ? context.l10n.stateRateLimitReady
                : context.l10n.stateRateLimitMessage(minutes),
            onRetry: canRetry ? retry : null,
          );
        },
      );
    }
    return StateMessage.error(
      message: context.l10n.profileLoadError,
      onRetry: retry,
    );
  }
}

final class _ProfileBody extends StatelessWidget {
  const new({
    required this.login,
    required this.profile,
    required this.repositories,
    required this.mayHaveMoreRepositories,
  });

  final String login;
  final UserProfile profile;
  final List<Repository> repositories;
  final bool mayHaveMoreRepositories;

  @override
  Widget build(BuildContext context) {
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    if (window == WindowSizeClass.expanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: ProfileHeader(profile: profile),
            ),
          ),
          Expanded(
            flex: 2,
            child: CustomScrollView(
              key: const PageStorageKey<String>('profile-repos'),
              slivers: _repositorySlivers(
                context,
                login: login,
                repositories: repositories,
                mayHaveMoreRepositories: mayHaveMoreRepositories,
                side: AppSpacing.xl,
              ),
            ),
          ),
        ],
      );
    }

    final scroll = CustomScrollView(
      key: const PageStorageKey<String>('profile-repos'),
      slivers: [
        SliverToBoxAdapter(child: ProfileHeader(profile: profile)),
        ..._repositorySlivers(
          context,
          login: login,
          repositories: repositories,
          mayHaveMoreRepositories: mayHaveMoreRepositories,
          side: window == WindowSizeClass.compact
              ? AppSpacing.lg
              : AppSpacing.xl,
        ),
      ],
    );
    if (window != WindowSizeClass.medium) {
      return scroll;
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
        child: scroll,
      ),
    );
  }
}

List<Widget> _repositorySlivers(
  BuildContext context, {
  required String login,
  required List<Repository> repositories,
  required bool mayHaveMoreRepositories,
  required double side,
}) {
  final bottomInset = MediaQuery.paddingOf(context).bottom;
  final heading = SliverPadding(
    padding: EdgeInsets.fromLTRB(side, AppSpacing.xl, side, AppSpacing.lg),
    sliver: const SliverToBoxAdapter(child: _RepositoriesHeading()),
  );
  if (repositories.isEmpty) {
    return [
      heading,
      SliverPadding(
        padding: EdgeInsets.only(bottom: bottomInset),
        sliver: SliverToBoxAdapter(
          child: StateMessage.empty(
            message: context.l10n.profileNoRepositories(login),
          ),
        ),
      ),
    ];
  }

  final theme = Theme.of(context);
  const corner = Radius.circular(AppRadius.lg);
  final lastIndex = repositories.length - 1;
  return [
    heading,
    SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: side),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card(theme.extension<AppColors>()!.cardShadow),
          color: theme.colorScheme.surfaceContainerLow,
        ),
        sliver: SliverList.builder(
          itemCount: repositories.length,
          itemBuilder: (context, index) {
            final repository = repositories[index];
            return RepoCard(
              repository: repository,
              borderRadius: BorderRadius.vertical(
                top: index == 0 ? corner : Radius.zero,
                bottom: index == lastIndex ? corner : Radius.zero,
              ),
              showDivider: index != lastIndex,
              onTap: () => _openRepository(context, login, repository.name),
            );
          },
        ),
      ),
    ),
    SliverPadding(
      padding: EdgeInsets.fromLTRB(
        side,
        AppSpacing.xl,
        side,
        AppSpacing.xxl + bottomInset,
      ),
      sliver: SliverToBoxAdapter(
        child: mayHaveMoreRepositories ? null : _ListEnd(login: login),
      ),
    ),
  ];
}

void _openRepository(BuildContext context, String owner, String name) {
  final path = AppRoutes.repoDetailPath(owner, name);
  if (path == null) {
    return;
  }
  unawaited(context.push(path));
}

final class _RepositoriesHeading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        context.l10n.profileRepositoriesHeader,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

final class _ListEnd extends StatelessWidget {
  const new({required this.login});

  final String login;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Column(
        children: [
          SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: scheme.onPrimaryContainer,
                size: AppSizes.icon,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.profileListEndTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.profileListEndMessage(login),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

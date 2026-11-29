import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(login, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: details.when(
          data: (value) => _ProfileBody(
            login: login,
            profile: value.profile,
            repositories: value.repositories,
          ),
          error: (error, _) {
            if (error is NotFoundFailure) {
              return StateMessage.empty(
                message: context.l10n.profileNotFound(login),
              );
            }
            if (error is RateLimitedFailure) {
              return RateLimitRecovery(
                resetAt: error.resetAt,
                builder: (context, minutes, canRetry) {
                  return StateMessage.rateLimit(
                    message: canRetry
                        ? context.l10n.stateRateLimitReady
                        : context.l10n.stateRateLimitMessage(minutes),
                    onRetry: canRetry
                        ? () {
                            unawaited(
                              ref
                                  .read(userProfileProvider(login).notifier)
                                  .retry(),
                            );
                          }
                        : null,
                  );
                },
              );
            }
            return StateMessage.error(
              message: context.l10n.profileLoadError,
              onRetry: () {
                unawaited(
                  ref.read(userProfileProvider(login).notifier).retry(),
                );
              },
            );
          },
          loading: () => const ProfileSkeleton(),
        ),
      ),
    );
  }
}

final class _ProfileBody extends StatelessWidget {
  const new({
    required this.login,
    required this.profile,
    required this.repositories,
  });

  final String login;
  final UserProfile profile;
  final List<Repository> repositories;

  @override
  Widget build(BuildContext context) {
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    if (window == WindowSizeClass.expanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ProfileHeader(profile: profile),
            ),
          ),
          Expanded(
            flex: 2,
            child: _RepoList(login: login, repositories: repositories),
          ),
        ],
      );
    }

    final scroll = CustomScrollView(
      key: const PageStorageKey<String>('profile-repos'),
      slivers: [
        SliverToBoxAdapter(child: ProfileHeader(profile: profile)),
        _repoSliver(context, window),
      ],
    );
    if (window != WindowSizeClass.medium) {
      return scroll;
    }
    return _MediumWidth(child: scroll);
  }

  Widget _repoSliver(BuildContext context, WindowSizeClass window) {
    if (repositories.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: StateMessage.empty(
          message: context.l10n.profileNoRepositories(login),
        ),
      );
    }

    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;
    return SliverPadding(
      padding: EdgeInsets.all(padding),
      sliver: SliverList.builder(
        itemCount: repositories.length,
        itemBuilder: (context, index) {
          return RepoCard(
            repository: repositories[index],
            onTap: () =>
                _openRepository(context, login, repositories[index].name),
          );
        },
      ),
    );
  }
}

void _openRepository(BuildContext context, String owner, String name) {
  final path = AppRoutes.repoDetailPath(owner, name);
  if (path == null) {
    return;
  }
  unawaited(context.push(path));
}

final class _MediumWidth extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > AppSizes.contentMaxWidth
            ? AppSizes.contentMaxWidth
            : constraints.maxWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: constraints.maxHeight,
            width: width,
            child: child,
          ),
        );
      },
    );
  }
}

final class _RepoList extends StatelessWidget {
  const new({required this.login, required this.repositories});

  final String login;
  final List<Repository> repositories;

  @override
  Widget build(BuildContext context) {
    if (repositories.isEmpty) {
      return StateMessage.empty(
        message: context.l10n.profileNoRepositories(login),
      );
    }

    return ListView.builder(
      key: const PageStorageKey<String>('profile-repos'),
      itemCount: repositories.length,
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemBuilder: (context, index) {
        return RepoCard(
          repository: repositories[index],
          onTap: () =>
              _openRepository(context, login, repositories[index].name),
        );
      },
    );
  }
}

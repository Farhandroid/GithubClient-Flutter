import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/user_profile_notifier.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_header.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:material_ui/material_ui.dart';

/// Repository taps open a WebView in a later change.
void pendingRepositoryTap() {}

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
          error: (_, _) => StateMessage.error(
            message: context.l10n.profileLoadError,
            onRetry: () {
              unawaited(ref.read(userProfileProvider(login).notifier).retry());
            },
          ),
          loading: () => const StateMessage.loading(),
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
    final header = ProfileHeader(profile: profile);
    final repos = _RepoList(login: login, repositories: repositories);
    final body = window == WindowSizeClass.expanded
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: SingleChildScrollView(child: header)),
              Expanded(flex: 2, child: repos),
            ],
          )
        : Column(
            children: [
              header,
              Expanded(child: repos),
            ],
          );

    if (window == WindowSizeClass.medium) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: body,
        ),
      );
    }
    return body;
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

    final now = DateTime.now();
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;

    return ListView.builder(
      key: const PageStorageKey<String>('profile-repos'),
      itemCount: repositories.length,
      padding: EdgeInsets.all(padding),
      itemBuilder: (context, index) {
        return RepoCard(
          now: now,
          onTap: pendingRepositoryTap,
          repository: repositories[index],
        );
      },
    );
  }
}

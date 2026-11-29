import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_notifier.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_state.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_skeleton.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class UserListScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.userListTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: users.when(
          data: (state) {
            if (state.users.isEmpty) {
              return StateMessage.empty(message: context.l10n.userListEmpty);
            }
            return _UserList(
              state: state,
              onLoadMore: () {
                unawaited(ref.read(userListProvider.notifier).loadMore());
              },
            );
          },
          error: (error, _) {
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
                              ref.read(userListProvider.notifier).retry(),
                            );
                          }
                        : null,
                  );
                },
              );
            }
            return StateMessage.error(
              message: context.l10n.userListLoadError,
              onRetry: () {
                unawaited(ref.read(userListProvider.notifier).retry());
              },
            );
          },
          loading: () => const UserListSkeleton(),
        ),
      ),
    );
  }
}

final class _UserList extends StatefulWidget {
  const new({required this.state, required this.onLoadMore});

  final UserListState state;
  final VoidCallback onLoadMore;

  @override
  State<_UserList> createState() => _UserListState();
}

final class _UserListState extends State<_UserList> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_loadIfNearEnd);
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(_UserList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _scheduleCheck();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_loadIfNearEnd);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final users = state.users;
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    final columns = window == WindowSizeClass.expanded ? 2 : 1;
    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;
    final rowCount = (users.length / columns).ceil();
    final showFooter = state.isLoadingMore || state.moreError != null;

    final list = ListView.builder(
      key: const PageStorageKey<String>('user-list'),
      controller: _controller,
      itemCount: rowCount + (showFooter ? 1 : 0),
      padding: EdgeInsets.all(padding),
      itemBuilder: (context, index) {
        if (index == rowCount) {
          final moreError = state.moreError;
          if (moreError is RateLimitedFailure) {
            return RateLimitRecovery(
              resetAt: moreError.resetAt,
              builder: (context, minutes, canRetry) {
                return _MoreFooter(
                  isLoading: false,
                  columns: columns,
                  message: canRetry
                      ? context.l10n.stateRateLimitReady
                      : context.l10n.stateRateLimitMessage(minutes),
                  retryEnabled: canRetry,
                  onRetry: widget.onLoadMore,
                );
              },
            );
          }
          return _MoreFooter(
            isLoading: state.isLoadingMore,
            columns: columns,
            message: context.l10n.userListLoadError,
            retryEnabled: true,
            onRetry: widget.onLoadMore,
          );
        }
        return Row(
          key: ValueKey('user-row-$index'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++)
              Expanded(
                child: index * columns + column < users.length
                    ? UserListTile(
                        user: users[index * columns + column],
                        onTap: () {
                          unawaited(
                            context.push(
                              AppRoutes.profilePath(
                                users[index * columns + column].login,
                              ),
                            ),
                          );
                        },
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        );
      },
    );

    if (window == WindowSizeClass.medium) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
          child: list,
        ),
      );
    }

    return list;
  }

  void _scheduleCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadIfNearEnd());
  }

  void _loadIfNearEnd() {
    if (!mounted || !_controller.hasClients) {
      return;
    }
    final current = widget.state;
    if (current.nextSince == null ||
        current.isLoadingMore ||
        current.moreError != null) {
      return;
    }
    final position = _controller.position;
    if (position.extentAfter <= position.viewportDimension) {
      widget.onLoadMore();
    }
  }
}

final class _MoreFooter extends StatelessWidget {
  const new({
    required this.isLoading,
    required this.columns,
    required this.message,
    required this.retryEnabled,
    required this.onRetry,
  });

  final bool isLoading;
  final int columns;
  final String message;
  final bool retryEnabled;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Semantics(
        label: context.l10n.commonLoading,
        child: ExcludeSemantics(
          child: Shimmer(child: UserListSkeletonRow(columns: columns)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: retryEnabled ? onRetry : null,
            child: Text(context.l10n.commonTryAgain),
          ),
        ],
      ),
    );
  }
}

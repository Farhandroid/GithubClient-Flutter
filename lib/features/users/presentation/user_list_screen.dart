import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/router/app_routes.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/state_announcement.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_notifier.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_state.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_header.dart';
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
      body: PageBackdrop(
        child: SafeArea(
          bottom: false,
          child: users.when(
            data: (state) {
              if (state.users.isEmpty) {
                return _UserListPage(
                  content: StateMessage.empty(
                    message: context.l10n.userListEmpty,
                  ),
                );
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
                return _UserListPage(
                  content: RateLimitRecovery(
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
                  ),
                );
              }
              return _UserListPage(
                content: StateMessage.error(
                  message: context.l10n.userListLoadError,
                  onRetry: () {
                    unawaited(ref.read(userListProvider.notifier).retry());
                  },
                ),
              );
            },
            loading: () => const _UserListPage(isLoading: true),
          ),
        ),
      ),
    );
  }
}

/// The header with a single non-list body: loading, empty or an error.
final class _UserListPage extends StatelessWidget {
  const new({this.content, this.isLoading = false});

  final Widget? content;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final layout = _ListLayout.of(context);
    final body = content;

    return layout.constrain(
      CustomScrollView(
        slivers: [
          SliverPadding(
            padding: layout.headerPadding,
            sliver: const SliverToBoxAdapter(child: UserListHeader()),
          ),
          if (isLoading) ...[
            SliverPadding(
              padding: layout.sectionPadding,
              sliver: const SliverToBoxAdapter(child: _SectionTitle()),
            ),
            SliverPadding(
              padding: layout.listPadding,
              sliver: SliverToBoxAdapter(
                child: UserListSkeleton(columns: layout.columns),
              ),
            ),
          ],
          if (body != null)
            SliverPadding(
              padding: EdgeInsets.only(bottom: layout.bottomInset),
              sliver: SliverToBoxAdapter(child: body),
            ),
        ],
      ),
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        context.l10n.userListAllUsers,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Columns, padding and width for the current window, shared by every state.
final class _ListLayout {
  const new({required this.window, required this.bottomInset});

  factory of(BuildContext context) {
    return _ListLayout(
      window: WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width),
      bottomInset: MediaQuery.paddingOf(context).bottom,
    );
  }

  final WindowSizeClass window;

  /// Rows scroll under the home indicator, so the last one stops above it.
  final double bottomInset;

  int get columns => window == WindowSizeClass.expanded ? 2 : 1;

  double get _side =>
      window == WindowSizeClass.compact ? AppSpacing.lg : AppSpacing.xl;

  EdgeInsets get headerPadding =>
      EdgeInsets.fromLTRB(_side, AppSpacing.xl, _side, 0);

  EdgeInsets get sectionPadding =>
      EdgeInsets.fromLTRB(_side, AppSpacing.xxl, _side, AppSpacing.lg);

  EdgeInsets get listPadding =>
      EdgeInsets.fromLTRB(_side, 0, _side, AppSpacing.xl + bottomInset);

  Widget constrain(Widget child) {
    if (window != WindowSizeClass.medium) {
      return child;
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
        child: child,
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
    final layout = _ListLayout.of(context);
    final columns = layout.columns;
    final rowCount = (users.length / columns).ceil();
    final showFooter = state.isLoadingMore || state.moreError != null;

    return layout.constrain(
      CustomScrollView(
        key: const PageStorageKey<String>('user-list'),
        controller: _controller,
        slivers: [
          SliverPadding(
            padding: layout.headerPadding,
            sliver: const SliverToBoxAdapter(child: UserListHeader()),
          ),
          SliverPadding(
            padding: layout.sectionPadding,
            sliver: const SliverToBoxAdapter(child: _SectionTitle()),
          ),
          SliverPadding(
            padding: layout.listPadding,
            sliver: SliverList.builder(
              itemCount: rowCount + (showFooter ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == rowCount) {
                  return _footer(context, state, columns);
                }
                return Padding(
                  key: ValueKey('user-row-$index'),
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var column = 0; column < columns; column++) ...[
                        if (column > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: index * columns + column < users.length
                              ? _tile(context, users[index * columns + column])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, User user) {
    return UserListTile(
      user: user,
      onTap: () {
        unawaited(context.push(AppRoutes.profilePath(user.login)));
      },
    );
  }

  Widget _footer(BuildContext context, UserListState state, int columns) {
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
    final l10n = context.l10n;
    if (isLoading) {
      return StateAnnouncement(
        message: l10n.commonLoading,
        child: Semantics(
          label: l10n.commonLoading,
          child: ExcludeSemantics(
            child: Shimmer(child: UserListSkeletonRow(columns: columns)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        children: [
          StateAnnouncement(
            key: ValueKey(retryEnabled),
            message: message,
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: retryEnabled ? onRetry : null,
            child: Text(l10n.commonTryAgain),
          ),
        ],
      ),
    );
  }
}

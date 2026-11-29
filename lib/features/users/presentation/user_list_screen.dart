import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/extensions/build_context_l10n.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/state_message.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_notifier.dart';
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
          data: (list) => list.isEmpty
              ? StateMessage.empty(message: context.l10n.userListEmpty)
              : _UserList(users: list),
          error: (error, _) {
            if (error is RateLimitedFailure) {
              return RateLimitRecovery(
                resetAt: error.resetAt,
                builder: (context, minutes, canRetry) {
                  return StateMessage.rateLimit(
                    message: context.l10n.stateRateLimitMessage(minutes),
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
          loading: () => const StateMessage.loading(),
        ),
      ),
    );
  }
}

final class _UserList extends StatelessWidget {
  const new({required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    final window = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);
    final columns = window == WindowSizeClass.expanded ? 2 : 1;
    final padding = window == WindowSizeClass.compact
        ? AppSpacing.lg
        : AppSpacing.xl;
    final rowCount = (users.length / columns).ceil();

    final list = ListView.builder(
      key: const PageStorageKey<String>('user-list'),
      itemCount: rowCount,
      padding: EdgeInsets.all(padding),
      itemBuilder: (context, index) {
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
                          final login = Uri.encodeComponent(
                            users[index * columns + column].login,
                          );
                          unawaited(context.push('/users/$login'));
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
}

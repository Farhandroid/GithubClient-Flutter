import 'package:github_client_flutter/core/no_retry.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_list_notifier.g.dart';

@Riverpod(retry: noRetry)
class UserListNotifier extends _$UserListNotifier {
  var _loadingMore = false;

  @override
  Future<UserListState> build() async {
    final page = await ref.watch(userRepositoryProvider).getUsers(since: null);
    return UserListState(users: page.users, nextSince: page.nextSince);
  }

  Future<void> retry() async {
    ref.invalidateSelf();
    await future;
  }

  /// Appends the next page. Does nothing while a page is already loading.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.nextSince == null || _loadingMore) {
      return;
    }
    _loadingMore = true;
    state = AsyncData(
      UserListState(
        users: current.users,
        nextSince: current.nextSince,
        isLoadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(userRepositoryProvider)
          .getUsers(since: current.nextSince);
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(
        UserListState(
          users: [...current.users, ...page.users],
          nextSince: page.users.isEmpty ? null : page.nextSince,
        ),
      );
    } on Object catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(
        UserListState(
          users: current.users,
          nextSince: current.nextSince,
          moreError: error,
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }
}

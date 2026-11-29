import 'package:github_client_flutter/core/no_retry.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_list_notifier.g.dart';

@Riverpod(retry: noRetry)
class UserListNotifier extends _$UserListNotifier {
  @override
  Future<List<User>> build() {
    return ref.watch(userRepositoryProvider).getUsers();
  }

  Future<void> retry() async {
    ref.invalidateSelf();
    await future;
  }
}

import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/get_users.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_list_notifier.g.dart';

Duration? noRetry(int retryCount, Object error) => null;

@Riverpod(retry: noRetry)
class UserListNotifier extends _$UserListNotifier {
  @override
  Future<List<User>> build() {
    return GetUsers(ref.watch(userRepositoryProvider))();
  }

  Future<void> retry() async {
    ref.invalidateSelf();
    await future;
  }
}

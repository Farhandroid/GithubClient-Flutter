import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

final class PendingUserRepository implements UserRepository {
  @override
  Future<List<User>> getUsers() => Completer<List<User>>().future;
}

final Override pendingUsersOverride = userRepositoryProvider.overrideWithValue(
  PendingUserRepository(),
);

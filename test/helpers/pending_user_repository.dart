import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

final class PendingUserRepository implements UserRepository {
  @override
  Future<UserPage> getUsers({required int? since}) =>
      Completer<UserPage>().future;
}

final Override pendingUsersOverride = userRepositoryProvider.overrideWithValue(
  PendingUserRepository(),
);

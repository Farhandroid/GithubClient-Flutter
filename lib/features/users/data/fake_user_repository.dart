import 'dart:async';

import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

/// Temporary stand-in until the GitHub API repository lands.
final class FakeUserRepository implements UserRepository {
  Timer? _timer;

  @override
  Future<List<User>> getUsers() {
    final completer = Completer<List<User>>();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 800), () {
      completer.complete(_users);
    });
    return completer.future;
  }

  void dispose() {
    _timer?.cancel();
  }
}

const _users = <User>[
  User(
    id: 1,
    login: 'mojombo',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
  ),
  User(
    id: 2,
    login: 'defunkt',
    avatarUrl: 'https://avatars.githubusercontent.com/u/2?v=4',
  ),
  User(
    id: 3,
    login: 'pjhyett',
    avatarUrl: 'https://avatars.githubusercontent.com/u/3?v=4',
  ),
  User(
    id: 4,
    login: 'wycats',
    avatarUrl: 'https://avatars.githubusercontent.com/u/4?v=4',
  ),
  User(
    id: 5,
    login: 'ezmobius',
    avatarUrl: 'https://avatars.githubusercontent.com/u/5?v=4',
  ),
  User(
    id: 6,
    login: 'ivey',
    avatarUrl: 'https://avatars.githubusercontent.com/u/6?v=4',
  ),
  User(
    id: 7,
    login: 'evanphx',
    avatarUrl: 'https://avatars.githubusercontent.com/u/7?v=4',
  ),
  User(
    id: 17,
    login: 'vanpelt',
    avatarUrl: 'https://avatars.githubusercontent.com/u/17?v=4',
  ),
  User(
    id: 18,
    login: 'wayneeseguin',
    avatarUrl: 'https://avatars.githubusercontent.com/u/18?v=4',
  ),
  User(
    id: 19,
    login: 'brynary',
    avatarUrl: 'https://avatars.githubusercontent.com/u/19?v=4',
  ),
  User(
    id: 20,
    login: 'kevinclark',
    avatarUrl: 'https://avatars.githubusercontent.com/u/20?v=4',
  ),
  User(
    id: 21,
    login: 'technoweenie',
    avatarUrl: 'https://avatars.githubusercontent.com/u/21?v=4',
  ),
];

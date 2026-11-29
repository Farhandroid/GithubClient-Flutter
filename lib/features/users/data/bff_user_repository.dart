import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/user_json.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

/// Pages of users from `GET /users?since=`, using `next_since` instead of Link.
final class BffUserRepository implements UserRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<UserPage> getUsers({required int? since}) async {
    final response = await _api.get(
      '/users',
      queryParameters: since == null ? null : {'since': since},
    );
    final json = userJsonObject(response.data);
    final listed = json?['users'];
    final nextSince = json?['next_since'];
    if (json == null || listed is! List<dynamic> || !_isNextSince(nextSince)) {
      throw const UnknownFailure();
    }

    final users = <User>[];
    for (final item in listed) {
      final user = userFromGitHubValue(item);
      if (user != null) {
        users.add(user);
      }
    }
    return UserPage(users: users, nextSince: nextSince as int?);
  }
}

bool _isNextSince(Object? value) => value == null || value is int;

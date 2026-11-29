import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/user_json.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

/// Pages of public users from `GET /users`.
final class GithubUserRepository implements UserRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<UserPage> getUsers({required int? since}) async {
    final response = await _api.get(
      '/users',
      queryParameters: since == null ? null : {'since': since},
    );
    final data = response.data;
    if (data is! List<dynamic>) {
      throw const UnknownFailure();
    }

    final users = <User>[];
    for (final item in data) {
      final user = userFromGitHubValue(item);
      if (user != null) {
        users.add(user);
      }
    }
    return UserPage(
      users: users,
      nextSince: _nextSince(response.headers['link']),
    );
  }
}

/// Dio splits one Link header on commas, so `rel="next"` can be a later entry.
int? _nextSince(List<String>? links) {
  if (links == null || links.isEmpty) {
    return null;
  }
  final match = RegExp(r'<([^>]+)>;\s*rel="next"').firstMatch(links.join(', '));
  final since = Uri.tryParse(match?.group(1) ?? '')?.queryParameters['since'];
  return int.tryParse(since ?? '');
}

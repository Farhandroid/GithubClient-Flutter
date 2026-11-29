import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/user_dto.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

/// First page of public users from `GET /users`.
final class GithubUserRepository implements UserRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<List<User>> getUsers() async {
    final response = await _api.get('/users');
    final data = response.data;
    if (data is! List<dynamic>) {
      throw const UnknownFailure();
    }

    final users = <User>[];
    for (final item in data) {
      final user = _readUser(item);
      if (user != null) {
        users.add(user);
      }
    }
    return users;
  }
}

User? _readUser(Object? item) {
  if (item is! Map) {
    return null;
  }
  final json = <String, dynamic>{};
  for (final entry in item.entries) {
    final key = entry.key;
    if (key is! String) {
      return null;
    }
    json[key] = entry.value;
  }
  if (!_isNullableInt(json['id']) ||
      !_isNullableString(json['login']) ||
      !_isNullableString(json['avatar_url'])) {
    return null;
  }
  return userFromDto(UserDto.fromJson(json));
}

bool _isNullableInt(Object? value) => value == null || value is int;

bool _isNullableString(Object? value) => value == null || value is String;

import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/profile/data/profile_dto.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// Public profile and repositories for one login.
final class GithubProfileRepository implements ProfileRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<UserProfile> getProfile(String login) async {
    final response = await _api.get(_userPath(login));
    final json = _object(response.data);
    if (json == null || !_profileTypes(json)) {
      throw const UnknownFailure();
    }
    final profile = profileFromDto(UserProfileDto.fromJson(json));
    if (profile == null) {
      throw const UnknownFailure();
    }
    return profile;
  }

  @override
  Future<List<Repository>> getRepositories(String login) async {
    final response = await _api.get(
      '${_userPath(login)}/repos',
      queryParameters: const {'per_page': 100, 'sort': 'updated'},
    );
    final data = response.data;
    if (data is! List<dynamic>) {
      throw const UnknownFailure();
    }

    final repositories = <Repository>[];
    for (final item in data) {
      final json = _object(item);
      if (json == null || !_repositoryTypes(json)) {
        continue;
      }
      final repository = repositoryFromDto(RepositoryDto.fromJson(json));
      if (repository != null) {
        repositories.add(repository);
      }
    }
    return repositories;
  }
}

String _userPath(String login) => '/users/${Uri.encodeComponent(login)}';

Map<String, dynamic>? _object(Object? item) {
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
  return json;
}

bool _profileTypes(Map<String, dynamic> json) {
  return _isNullableString(json['login']) &&
      _isNullableString(json['name']) &&
      _isNullableString(json['avatar_url']) &&
      _isNullableString(json['bio']) &&
      _isNullableInt(json['followers']) &&
      _isNullableInt(json['following']) &&
      _isNullableInt(json['public_repos']);
}

bool _repositoryTypes(Map<String, dynamic> json) {
  return _isNullableInt(json['id']) &&
      _isNullableString(json['name']) &&
      _isNullableString(json['description']) &&
      _isNullableString(json['language']) &&
      _isNullableInt(json['stargazers_count']) &&
      _isNullableString(json['updated_at']) &&
      _isNullableBool(json['fork']) &&
      _isNullableString(json['html_url']);
}

bool _isNullableInt(Object? value) => value == null || value is int;

bool _isNullableString(Object? value) => value == null || value is String;

bool _isNullableBool(Object? value) => value == null || value is bool;

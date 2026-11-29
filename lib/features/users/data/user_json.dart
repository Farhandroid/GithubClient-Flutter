import 'package:github_client_flutter/features/users/data/user_dto.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';

Map<String, dynamic>? userJsonObject(Object? item) {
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

User? userFromGitHubValue(Object? item) {
  final json = userJsonObject(item);
  if (json == null) {
    return null;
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

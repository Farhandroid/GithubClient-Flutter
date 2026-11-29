// Freezed requires the class name on its factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// One user object from `GET /users`. Missing fields stay null.
@freezed
abstract class UserDto with _$UserDto {
  const factory UserDto({
    int? id,
    String? login,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);
}

/// A domain user, or null when a required field is missing.
User? userFromDto(UserDto dto) {
  final id = dto.id;
  final login = dto.login;
  final avatarUrl = dto.avatarUrl;
  if (id == null ||
      login == null ||
      login.isEmpty ||
      avatarUrl == null ||
      avatarUrl.isEmpty) {
    return null;
  }
  return User(id: id, login: login, avatarUrl: avatarUrl);
}

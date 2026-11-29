// Freezed requires the class name on its factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

part 'profile_dto.freezed.dart';
part 'profile_dto.g.dart';

/// One user from `GET /users/{login}`. Missing fields stay null.
@freezed
abstract class UserProfileDto with _$UserProfileDto {
  const factory UserProfileDto({
    String? login,
    String? name,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    String? bio,
    int? followers,
    int? following,
    @JsonKey(name: 'public_repos') int? publicRepos,
  }) = _UserProfileDto;

  factory UserProfileDto.fromJson(Map<String, dynamic> json) =>
      _$UserProfileDtoFromJson(json);
}

/// One repository from `GET /users/{login}/repos`.
@freezed
abstract class RepositoryDto with _$RepositoryDto {
  const factory RepositoryDto({
    int? id,
    String? name,
    String? description,
    String? language,
    @JsonKey(name: 'stargazers_count') int? stars,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'fork') bool? isFork,
    @JsonKey(name: 'html_url') String? htmlUrl,
  }) = _RepositoryDto;

  factory RepositoryDto.fromJson(Map<String, dynamic> json) =>
      _$RepositoryDtoFromJson(json);
}

/// A domain profile, or null when a required field is missing.
UserProfile? profileFromDto(UserProfileDto dto) {
  final login = dto.login;
  final avatarUrl = dto.avatarUrl;
  final followers = dto.followers;
  final following = dto.following;
  final publicRepos = dto.publicRepos;
  if (login == null ||
      login.isEmpty ||
      avatarUrl == null ||
      avatarUrl.isEmpty ||
      followers == null ||
      following == null ||
      publicRepos == null) {
    return null;
  }
  return UserProfile(
    login: login,
    name: dto.name,
    avatarUrl: avatarUrl,
    bio: dto.bio,
    followers: followers,
    following: following,
    publicRepos: publicRepos,
  );
}

/// A domain repository, or null when a required field is missing.
Repository? repositoryFromDto(RepositoryDto dto) {
  final id = dto.id;
  final name = dto.name;
  final stars = dto.stars;
  final isFork = dto.isFork;
  final htmlUrl = dto.htmlUrl;
  final updatedAt = _updatedAt(dto.updatedAt);
  if (id == null ||
      name == null ||
      name.isEmpty ||
      stars == null ||
      isFork == null ||
      htmlUrl == null ||
      htmlUrl.isEmpty ||
      updatedAt == null) {
    return null;
  }
  return Repository(
    id: id,
    name: name,
    description: dto.description,
    language: dto.language,
    stars: stars,
    updatedAt: updatedAt,
    isFork: isFork,
    htmlUrl: htmlUrl,
  );
}

DateTime? _updatedAt(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }
  try {
    return DateTime.parse(value).toUtc();
  } on FormatException {
    return null;
  }
}

import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/profile/data/profile_json.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// Public profile and repositories for one login.
final class GithubProfileRepository implements ProfileRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<ProfileDetails> getProfileDetails(String login) async {
    final path = '/users/${Uri.encodeComponent(login)}';
    late final UserProfile profile;
    late final List<Repository> repositories;
    await Future.wait([
      _loadProfile(path).then((value) => profile = value),
      _loadRepositories(path).then((value) => repositories = value),
    ]);
    return ProfileDetails(profile: profile, repositories: repositories);
  }

  Future<UserProfile> _loadProfile(String path) async {
    final response = await _api.get(path);
    final json = jsonObject(response.data);
    if (json == null) {
      throw const UnknownFailure();
    }
    return readProfileObject(json);
  }

  Future<List<Repository>> _loadRepositories(String path) async {
    final response = await _api.get(
      '$path/repos',
      queryParameters: const {'per_page': 100, 'sort': 'updated'},
    );
    return readRepositoryList(response.data);
  }
}

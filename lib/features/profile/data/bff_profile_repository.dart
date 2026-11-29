import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/profile/data/profile_json.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';

/// One profile response from `GET /users/{login}/profile`.
final class BffProfileRepository implements ProfileRepository {
  const new(this._api);

  final GithubApi _api;

  @override
  Future<ProfileDetails> getProfileDetails(String login) async {
    final response = await _api.get(
      '/users/${Uri.encodeComponent(login)}/profile',
    );
    final json = jsonObject(response.data);
    final profileJson = jsonObject(json?['profile']);
    if (json == null || profileJson == null) {
      throw const UnknownFailure();
    }
    return ProfileDetails(
      profile: readProfileObject(profileJson),
      repositories: readRepositoryList(json['repositories']),
    );
  }
}

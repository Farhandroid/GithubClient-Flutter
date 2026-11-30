import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/network/bff_api.dart';
import 'package:github_client_flutter/features/profile/data/profile_json.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';

/// The most repositories one profile response holds. The BFF asks GitHub for
/// a single page of this size (`per_page` in bff/src/handlers/profile.ts), so
/// the two values must stay equal.
const bffRepositoryPageSize = 100;

/// One profile response from `GET /users/{login}/profile`.
final class BffProfileRepository implements ProfileRepository {
  const new(this._api);

  final BffApi _api;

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
    final repositoryJson = json['repositories'];
    return ProfileDetails(
      profile: readProfileObject(profileJson),
      repositories: readRepositoryList(repositoryJson),
      mayHaveMoreRepositories:
          repositoryJson is List<dynamic> &&
          repositoryJson.length >= bffRepositoryPageSize,
    );
  }
}

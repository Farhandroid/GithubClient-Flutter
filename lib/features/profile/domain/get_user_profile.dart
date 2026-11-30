import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile_details.dart';

/// Loads a profile and its own repositories, newest update first.
final class GetUserProfile {
  const new(this._repository);

  final ProfileRepository _repository;

  Future<UserProfileDetails> call(String login) async {
    final details = await _repository.getProfileDetails(login);
    final own = [
      for (final repository in details.repositories)
        if (!repository.isFork) repository,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return UserProfileDetails(
      profile: details.profile,
      repositories: own,
      mayHaveMoreRepositories: details.mayHaveMoreRepositories,
    );
  }
}

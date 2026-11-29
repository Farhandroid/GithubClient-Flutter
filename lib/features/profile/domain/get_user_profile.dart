import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile_details.dart';

/// Loads a profile and its own repositories, newest update first.
final class GetUserProfile {
  const new(this._repository);

  final ProfileRepository _repository;

  Future<UserProfileDetails> call(String login) async {
    late final UserProfile profile;
    late final List<Repository> repositories;
    await Future.wait([
      _repository.getProfile(login).then((value) => profile = value),
      _repository.getRepositories(login).then((value) => repositories = value),
    ]);
    final own = [
      for (final repository in repositories)
        if (!repository.isFork) repository,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return UserProfileDetails(profile: profile, repositories: own);
  }
}

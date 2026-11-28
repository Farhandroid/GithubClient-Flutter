import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> getProfile(String login);

  Future<List<Repository>> getRepositories(String login);
}

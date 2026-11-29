import 'package:github_client_flutter/features/profile/domain/profile_details.dart';

abstract interface class ProfileRepository {
  /// The profile and every repository, including forks.
  Future<ProfileDetails> getProfileDetails(String login);
}

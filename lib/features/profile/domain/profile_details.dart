import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// A profile and every repository the API returned, including forks.
final class ProfileDetails {
  const new({required this.profile, required this.repositories});

  final UserProfile profile;
  final List<Repository> repositories;
}

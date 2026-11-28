import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// A profile and the repositories the screen should show.
final class UserProfileDetails {
  const new({required this.profile, required this.repositories});

  final UserProfile profile;
  final List<Repository> repositories;
}

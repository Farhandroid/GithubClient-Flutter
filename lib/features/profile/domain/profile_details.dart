import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// A profile and every repository the API returned, including forks.
final class ProfileDetails {
  const new({
    required this.profile,
    required this.repositories,
    this.mayHaveMoreRepositories = false,
  });

  final UserProfile profile;
  final List<Repository> repositories;

  /// True when the API returned a full page, so GitHub may have more
  /// repositories than [repositories] holds.
  final bool mayHaveMoreRepositories;
}

import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// A profile and the repositories the screen should show.
final class UserProfileDetails {
  const new({
    required this.profile,
    required this.repositories,
    this.mayHaveMoreRepositories = false,
  });

  final UserProfile profile;
  final List<Repository> repositories;

  /// True when the list may be cut short, so the screen must not say it
  /// shows every repository.
  final bool mayHaveMoreRepositories;
}

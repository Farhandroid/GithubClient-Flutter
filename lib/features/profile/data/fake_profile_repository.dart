import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

/// Temporary stand-in until the GitHub API repository lands.
final class FakeProfileRepository implements ProfileRepository {
  @override
  Future<UserProfile> getProfile(String login) {
    return Future<UserProfile>.delayed(
      const Duration(milliseconds: 800),
      () => _profile(login),
    );
  }

  @override
  Future<List<Repository>> getRepositories(String login) {
    return Future<List<Repository>>.delayed(
      const Duration(milliseconds: 800),
      () => _repositories,
    );
  }
}

UserProfile _profile(String login) {
  final known = login == 'mojombo';
  return UserProfile(
    login: login,
    name: known ? 'Tom Preston-Werner' : null,
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
    bio: known ? 'GitHub cofounder.' : null,
    followers: known ? 24000 : 12,
    following: known ? 11 : 2,
    publicRepos: known ? 62 : 3,
  );
}

final _repositories = <Repository>[
  Repository(
    id: 1,
    name: 'god',
    description: 'Process monitoring.',
    language: 'Ruby',
    stars: 2200,
    updatedAt: DateTime.utc(2025, 3, 2),
    isFork: false,
    htmlUrl: 'https://github.com/mojombo/god',
  ),
  Repository(
    id: 2,
    name: 'github-flavored-markdown',
    description: 'A fork kept to show filtering.',
    language: 'Ruby',
    stars: 1,
    updatedAt: DateTime.utc(2026),
    isFork: true,
    htmlUrl: 'https://github.com/mojombo/github-flavored-markdown',
  ),
  Repository(
    id: 3,
    name: 'grit',
    description: null,
    language: null,
    stars: 1900,
    updatedAt: DateTime.utc(2024, 6),
    isFork: false,
    htmlUrl: 'https://github.com/mojombo/grit',
  ),
];

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/profile/domain/get_user_profile.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

void main() {
  const profile = UserProfile(
    login: 'mojombo',
    name: 'Tom Preston-Werner',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
    bio: 'GitHub cofounder.',
    followers: 24000,
    following: 11,
    publicRepos: 62,
  );
  final older = Repository(
    id: 3,
    name: 'grit',
    description: null,
    language: null,
    stars: 1900,
    updatedAt: DateTime.utc(2024, 6),
    isFork: false,
    htmlUrl: 'https://github.com/mojombo/grit',
  );
  final newer = Repository(
    id: 1,
    name: 'god',
    description: 'Process monitoring.',
    language: 'Ruby',
    stars: 2200,
    updatedAt: DateTime.utc(2025, 3, 2),
    isFork: false,
    htmlUrl: 'https://github.com/mojombo/god',
  );
  final fork = Repository(
    id: 2,
    name: 'github-flavored-markdown',
    description: 'A fork.',
    language: 'Ruby',
    stars: 1,
    updatedAt: DateTime.utc(2026),
    isFork: true,
    htmlUrl: 'https://github.com/mojombo/github-flavored-markdown',
  );

  test('keeps the profile fields', () {
    expect(profile.login, 'mojombo');
    expect(profile.name, 'Tom Preston-Werner');
    expect(profile.bio, 'GitHub cofounder.');
    expect(profile.followers, 24000);
    expect(older.isFork, isFalse);
    expect(fork.isFork, isTrue);
    expect(fork.htmlUrl, 'https://github.com/mojombo/github-flavored-markdown');
  });

  test('drops forks and sorts by newest update', () async {
    final details = await GetUserProfile(
      _FixedProfileRepository([fork, older, newer]),
    ).call('mojombo');

    expect(details.profile.login, profile.login);
    expect(details.repositories.map((repo) => repo.name), ['god', 'grit']);
    expect(details.mayHaveMoreRepositories, isFalse);
  });

  test('passes on that the list may be cut short', () async {
    final details = await GetUserProfile(
      _FixedProfileRepository([newer], mayHaveMoreRepositories: true),
    ).call('mojombo');

    expect(details.mayHaveMoreRepositories, isTrue);
  });
}

final class _FixedProfileRepository implements ProfileRepository {
  new(this.repositories, {this.mayHaveMoreRepositories = false});

  final List<Repository> repositories;
  final bool mayHaveMoreRepositories;

  @override
  Future<ProfileDetails> getProfileDetails(String login) async {
    return ProfileDetails(
      profile: const UserProfile(
        login: 'mojombo',
        name: 'Tom Preston-Werner',
        avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
        bio: 'GitHub cofounder.',
        followers: 24000,
        following: 11,
        publicRepos: 62,
      ),
      repositories: repositories,
      mayHaveMoreRepositories: mayHaveMoreRepositories,
    );
  }
}

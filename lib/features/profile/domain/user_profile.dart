final class UserProfile {
  const new({
    required this.login,
    required this.name,
    required this.avatarUrl,
    required this.bio,
    required this.followers,
    required this.following,
    required this.publicRepos,
  });

  final String login;
  final String? name;
  final String avatarUrl;
  final String? bio;
  final int followers;
  final int following;
  final int publicRepos;
}

import 'package:github_client_flutter/features/repo_detail/domain/repository_page.dart';

abstract final class AppRoutes {
  static const userList = '/';

  static const userProfile = '/users/:login';

  static const repoDetail = '/repos/:owner/:name';

  static String profilePath(String login) {
    return '/users/${Uri.encodeComponent(login)}';
  }

  static String? repoDetailPath(String owner, String name) {
    if (!isRepoPathSegment(owner) || !isRepoPathSegment(name)) {
      return null;
    }
    return '/repos/${Uri.encodeComponent(owner)}/${Uri.encodeComponent(name)}';
  }
}

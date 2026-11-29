abstract final class AppRoutes {
  static const userList = '/';

  static const userProfile = '/users/:login';

  static String profilePath(String login) {
    return '/users/${Uri.encodeComponent(login)}';
  }
}

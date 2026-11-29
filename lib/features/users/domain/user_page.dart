import 'package:github_client_flutter/features/users/domain/user.dart';

/// One page of users and the cursor for the following page.
final class UserPage {
  const new({required this.users, required this.nextSince});

  final List<User> users;

  /// GitHub `since` value from the `rel="next"` link. Null ends the list.
  final int? nextSince;
}

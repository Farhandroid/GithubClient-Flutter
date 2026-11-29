import 'package:github_client_flutter/features/users/domain/user.dart';

/// Users loaded so far, plus the state of the following page.
final class UserListState {
  const new({
    required this.users,
    required this.nextSince,
    this.isLoadingMore = false,
    this.moreError,
  });

  final List<User> users;
  final int? nextSince;
  final bool isLoadingMore;
  final Object? moreError;
}

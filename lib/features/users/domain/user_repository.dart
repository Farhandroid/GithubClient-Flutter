import 'package:github_client_flutter/features/users/domain/user.dart';

abstract interface class UserRepository {
  Future<List<User>> getUsers();
}

import 'package:github_client_flutter/features/users/domain/user_page.dart';

abstract interface class UserRepository {
  Future<UserPage> getUsers({required int? since});
}

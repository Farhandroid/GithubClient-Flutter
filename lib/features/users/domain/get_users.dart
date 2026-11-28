import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';

final class GetUsers {
  const new(this._repository);

  final UserRepository _repository;

  Future<List<User>> call() => _repository.getUsers();
}

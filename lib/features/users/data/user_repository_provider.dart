import 'package:github_client_flutter/features/users/data/fake_user_repository.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_repository_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  final repository = FakeUserRepository();
  ref.onDispose(repository.dispose);
  return repository;
}

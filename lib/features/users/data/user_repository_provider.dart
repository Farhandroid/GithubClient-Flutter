import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/github_user_repository.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_repository_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  return GithubUserRepository(ref.watch(githubApiProvider));
}

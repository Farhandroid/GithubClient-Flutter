import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/users/data/bff_user_repository.dart';
import 'package:github_client_flutter/features/users/data/github_user_repository.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_repository_provider.g.dart';

@riverpod
UserRepository userRepository(Ref ref) {
  final api = ref.watch(githubApiProvider);
  if (ref.watch(apiConfigProvider).usesBff) {
    return BffUserRepository(api);
  }
  return GithubUserRepository(api);
}

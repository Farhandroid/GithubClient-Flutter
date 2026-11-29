import 'package:github_client_flutter/core/config/api_config.dart';
import 'package:github_client_flutter/core/network/github_api.dart';
import 'package:github_client_flutter/features/profile/data/bff_profile_repository.dart';
import 'package:github_client_flutter/features/profile/data/github_profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository_provider.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) {
  final api = ref.watch(githubApiProvider);
  if (ref.watch(apiConfigProvider).usesBff) {
    return BffProfileRepository(api);
  }
  return GithubProfileRepository(api);
}

import 'package:github_client_flutter/core/network/bff_api.dart';
import 'package:github_client_flutter/features/profile/data/bff_profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository_provider.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) {
  return BffProfileRepository(ref.watch(bffApiProvider));
}

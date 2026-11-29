import 'package:github_client_flutter/features/profile/data/fake_profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository_provider.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) => FakeProfileRepository();

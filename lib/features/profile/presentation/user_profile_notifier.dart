import 'package:github_client_flutter/core/no_retry.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/get_user_profile.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile_details.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_profile_notifier.g.dart';

@Riverpod(retry: noRetry)
class UserProfileNotifier extends _$UserProfileNotifier {
  @override
  Future<UserProfileDetails> build(String login) {
    return GetUserProfile(ref.watch(profileRepositoryProvider)).call(login);
  }

  Future<void> retry() async {
    ref.invalidateSelf();
    await future;
  }
}

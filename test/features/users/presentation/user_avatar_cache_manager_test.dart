import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';

void main() {
  test('defaults to the package cache manager', () {
    final container = ProviderContainer.test();

    expect(container.read(userAvatarCacheManagerProvider), isNull);
  });
}

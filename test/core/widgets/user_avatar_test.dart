import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/offline_cache_manager.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the first letter at the requested size', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: UserAvatar(
          imageUrl: 'https://example.com/1',
          login: 'mojombo',
          size: AppSizes.avatarList,
        ),
      ),
      overrides: [
        userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
      ],
    );

    expect(find.text('M'), findsOneWidget);
    expect(
      tester.getSize(find.byType(UserAvatar)),
      const Size.square(AppSizes.avatarList),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('is a circle by default', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: UserAvatar(
          imageUrl: 'https://example.com/1',
          login: 'mojombo',
          size: AppSizes.avatarList,
        ),
      ),
      overrides: [
        userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
      ],
    );

    expect(find.byType(ClipOval), findsOneWidget);
    expect(find.byType(ClipRRect), findsNothing);
  });

  testWidgets('is a rounded square when a radius is given', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: UserAvatar(
          imageUrl: 'https://example.com/1',
          login: 'mojombo',
          size: AppSizes.avatarList,
          radius: AppRadius.sm,
        ),
      ),
      overrides: [
        userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
      ],
    );

    expect(find.byType(ClipOval), findsNothing);
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(find.text('M'), findsOneWidget);
  });
}

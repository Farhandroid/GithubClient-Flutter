import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_header.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/offline_cache_manager.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  const profile = UserProfile(
    login: 'mojombo',
    name: 'Tom Preston-Werner',
    avatarUrl: 'https://example.com/1',
    bio: 'GitHub cofounder.',
    followers: 24000,
    following: 11,
    publicRepos: 62,
  );
  final overrides = [
    userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
  ];

  testWidgets('shows the name, login, bio and compact stats', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: profile)),
      overrides: overrides,
    );

    expect(find.text('Tom Preston-Werner'), findsOneWidget);
    expect(find.text('@mojombo'), findsOneWidget);
    expect(find.text('GitHub cofounder.'), findsOneWidget);
    expect(find.text('24k'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.profileFollowers(24000)), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('uses the login when the name is missing', (tester) async {
    const unnamed = UserProfile(
      login: 'defunkt',
      name: null,
      avatarUrl: 'https://example.com/2',
      bio: null,
      followers: 1,
      following: 1,
      publicRepos: 1,
    );
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: unnamed)),
      overrides: overrides,
    );

    expect(find.text('defunkt'), findsWidgets);
    expect(find.text('@defunkt'), findsOneWidget);
    expect(find.text('GitHub cofounder.'), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/offline_cache_manager.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  const user = User(
    id: 1,
    login: 'mojombo',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
  );
  final l10n = lookupAppLocalizations(const Locale('en'));
  final overrides = [
    userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
  ];

  testWidgets('shows the login and the letter fallback', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );

    expect(find.text(user.login), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without onTap it is not a button', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(UserListTile)),
      isSemantics(label: user.login, isButton: false),
    );
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('with onTap it is a button and calls back', (tester) async {
    var tapped = false;
    await tester.pumpApp(
      Scaffold(
        body: UserListTile(user: user, onTap: () => tapped = true),
      ),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(UserListTile)),
      isSemantics(
        label: l10n.userListTileSemantics(user.login),
        isButton: true,
      ),
    );

    await tester.tap(find.byType(UserListTile));
    expect(tapped, isTrue);
  });

  testWidgets('shows the chevron only when the row can be tapped', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);

    await tester.pumpApp(
      Scaffold(
        body: UserListTile(user: user, onTap: () {}),
      ),
      overrides: overrides,
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });
}

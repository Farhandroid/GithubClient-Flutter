import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/offline_cache_manager.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/real_fonts.dart';
import '../../../../helpers/rendered_text.dart';

void main() {
  setUpAll(loadRealFonts);

  final overrides = [
    userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
  ];
  const logins = [
    'mojombo',
    'defunkt',
    'pjhyett',
    'wycats',
    'ezmobius',
    'ivey',
    'evanphx',
    'vanpelt',
    'wayneeseguin',
  ];

  testWidgets('no login breaks mid-word at 310% text on a 402 pt phone', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpApp(
      Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              for (final (index, login) in logins.indexed)
                UserListTile(
                  user: User(
                    id: index,
                    login: login,
                    avatarUrl: 'https://example.com/$index',
                  ),
                  onTap: () {},
                ),
            ],
          ),
        ),
      ),
      overrides: overrides,
    );

    for (final login in logins) {
      expect(
        wordsBrokenAcrossLines(renderedParagraph(tester, find.text(login))),
        isEmpty,
        reason: '"$login" is split across lines.',
      );
    }
    expect(tester.takeException(), isNull);
  });
}

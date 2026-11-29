import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 6, 15, 12);
  final overrides = [clockProvider.overrideWithValue(() => now)];
  final repository = Repository(
    id: 1,
    name: 'god',
    description: 'Process monitoring.',
    language: 'Ruby',
    stars: 2200,
    updatedAt: now.subtract(const Duration(days: 4)),
    isFork: false,
    htmlUrl: 'https://github.com/mojombo/god',
  );

  testWidgets('shows the repo and announces the full label', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(onTap: () {}, repository: repository),
      ),
      overrides: overrides,
    );

    expect(find.text('god'), findsOneWidget);
    expect(find.text('Process monitoring.'), findsOneWidget);
    expect(find.text('Ruby'), findsOneWidget);
    expect(find.text('2.2k'), findsOneWidget);
    expect(find.text(l10n.repoCardUpdatedDays(4)), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        l10n.repoCardSemantics('god', 'Process monitoring.', 2200, 'Ruby'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('without onTap it is not a button', (tester) async {
    await tester.pumpApp(
      Scaffold(body: RepoCard(repository: repository)),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(RepoCard)),
      isSemantics(
        isButton: false,
        label: l10n.repoCardReadOnlySemantics(
          'god',
          'Process monitoring.',
          2200,
          'Ruby',
        ),
      ),
    );
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('with onTap it is a button and calls back', (tester) async {
    var tapped = false;
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(onTap: () => tapped = true, repository: repository),
      ),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(RepoCard)),
      isSemantics(
        isButton: true,
        label: l10n.repoCardSemantics(
          'god',
          'Process monitoring.',
          2200,
          'Ruby',
        ),
      ),
    );
    await tester.tap(find.byType(RepoCard));
    expect(tapped, isTrue);
  });

  testWidgets('hides an empty description and language', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(
          onTap: () {},
          repository: Repository(
            id: 3,
            name: 'grit',
            description: null,
            language: null,
            stars: 1,
            updatedAt: now,
            isFork: false,
            htmlUrl: 'https://github.com/mojombo/grit',
          ),
        ),
      ),
      overrides: overrides,
    );

    expect(find.text('grit'), findsOneWidget);
    expect(find.text('Ruby'), findsNothing);
    expect(
      find.bySemanticsLabel(l10n.repoCardSemanticsNameOnly('grit', 1)),
      findsOneWidget,
    );
  });

  testWidgets('announces a card that has a description and no language', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(
          onTap: () {},
          repository: Repository(
            id: 4,
            name: 'docs',
            description: 'Notes.',
            language: null,
            stars: 3,
            updatedAt: now,
            isFork: false,
            htmlUrl: 'https://github.com/mojombo/docs',
          ),
        ),
      ),
      overrides: overrides,
    );

    expect(
      find.bySemanticsLabel(
        l10n.repoCardSemanticsNoLanguage('docs', 'Notes.', 3),
      ),
      findsOneWidget,
    );
  });
}

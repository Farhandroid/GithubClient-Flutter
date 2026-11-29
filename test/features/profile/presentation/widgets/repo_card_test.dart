import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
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

  testWidgets('draws a divider only when asked', (tester) async {
    await tester.pumpApp(
      Scaffold(body: RepoCard(repository: repository)),
      overrides: overrides,
    );
    expect(find.byType(Divider), findsNothing);

    await tester.pumpApp(
      Scaffold(body: RepoCard(repository: repository, showDivider: true)),
      overrides: overrides,
    );
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('clips the ripple to its position in the group', (tester) async {
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.lg));
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(
          repository: repository,
          onTap: () {},
          borderRadius: radius,
        ),
      ),
      overrides: overrides,
    );

    expect(tester.widget<InkWell>(find.byType(InkWell)).borderRadius, radius);
    expect(
      tester
          .widget<Material>(
            find.descendant(
              of: find.byType(RepoCard),
              matching: find.byType(Material),
            ),
          )
          .type,
      MaterialType.transparency,
    );
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name shows the star color and a mono count', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: ColoredBox(
            color: theme.colorScheme.surfaceContainerLow,
            child: RepoCard(repository: repository, onTap: () {}),
          ),
        ),
        overrides: overrides,
        themeMode: mode,
      );

      expect(
        tester.widget<Icon>(find.byIcon(Icons.star_rounded)).color,
        theme.extension<AppColors>()!.star,
      );
      expect(
        tester.widget<Text>(find.text('2.2k')).style,
        theme.extension<AppTextStyles>()!.monoLabel,
      );
      expect(
        tester.widget<Text>(find.text('god')).style?.color,
        theme.colorScheme.onSurface,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}

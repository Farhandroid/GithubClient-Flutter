import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/widgets/row_arrow.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/focus_ring.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/rendered_text.dart';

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
        'god, Process monitoring, 2,200 stars, written in Ruby. '
        'Updated 4 days ago. Opens repository.',
      ),
      findsOneWidget,
    );
  });

  for (final (textScale, nameLines, descriptionLines) in [
    (1.0, 1, 3),
    (2.0, 2, null),
  ]) {
    final percent = (textScale * 100).round();
    testWidgets('at $percent% text the name takes up to $nameLines line(s) '
        'and the description up to '
        '${descriptionLines ?? 'any number of'} lines', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final longRepository = Repository(
        id: 2,
        name: 'god-process-monitoring-framework-written-in-ruby',
        description:
            'A process monitoring framework that keeps your services '
            'running and restarts them when they crash, use too much '
            'memory or stop answering. Configured in plain Ruby, with '
            'notifications by email, chat and webhooks when it acts.',
        language: 'Ruby',
        stars: 2,
        updatedAt: now,
        isFork: false,
        htmlUrl: 'https://github.com/mojombo/god',
      );

      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: RepoCard(onTap: () {}, repository: longRepository),
          ),
        ),
        overrides: overrides,
      );

      final name = find.text(longRepository.name);
      final description = find.text(longRepository.description!);
      expect(renderedParagraph(tester, name).maxLines, nameLines);
      expect(renderedLineCount(tester, name), nameLines);
      expect(renderedParagraph(tester, description).maxLines, descriptionLines);
      expect(
        renderedParagraph(tester, description).didExceedMaxLines,
        descriptionLines != null,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('without onTap it is not a button', (tester) async {
    await tester.pumpApp(
      Scaffold(body: RepoCard(repository: repository)),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(RepoCard)),
      isSemantics(
        isButton: false,
        label:
            'god, Process monitoring, 2,200 stars, written in Ruby. '
            'Updated 4 days ago.',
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
        label:
            'god, Process monitoring, 2,200 stars, written in Ruby. '
            'Updated 4 days ago. Opens repository.',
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
      find.bySemanticsLabel(
        'grit, 1 star. Updated just now. Opens repository.',
      ),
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
        'docs, Notes, 3 stars. Updated just now. Opens repository.',
      ),
      findsOneWidget,
    );
  });

  for (final (description, language, isTappable, label) in [
    (
      'A parser...',
      null,
      false,
      'docs, A parser, 3,254 stars. Updated just now.',
    ),
    (
      null,
      'Ruby',
      false,
      'docs, 3,254 stars, written in Ruby. Updated just now.',
    ),
    ('...', null, false, 'docs, 3,254 stars. Updated just now.'),
    (
      ' Notes. ',
      'Ruby',
      true,
      'docs, Notes, 3,254 stars, written in Ruby. Updated just now. '
          'Opens repository.',
    ),
    (
      null,
      'Ruby',
      true,
      'docs, 3,254 stars, written in Ruby. Updated just now. '
          'Opens repository.',
    ),
  ]) {
    testWidgets('reads "$label"', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: RepoCard(
            onTap: isTappable ? () {} : null,
            repository: Repository(
              id: 5,
              name: 'docs',
              description: description,
              language: language,
              stars: 3254,
              updatedAt: now,
              isFork: false,
              htmlUrl: 'https://github.com/mojombo/docs',
            ),
          ),
        ),
        overrides: overrides,
      );

      expect(
        tester.getSemantics(find.byType(RepoCard)),
        isSemantics(label: label, isButton: isTappable),
      );
    });
  }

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

  testWidgets('a tappable row ends with an arrow and shows the focus ring', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        body: RepoCard(onTap: () {}, repository: repository),
      ),
      overrides: overrides,
    );
    expect(find.byType(RowArrow), findsOneWidget);
    expect(isFocusRingVisible(tester, find.byType(RepoCard)), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(isFocusRingVisible(tester, find.byType(RepoCard)), isTrue);
  });

  testWidgets('a row that cannot be opened has no arrow', (tester) async {
    await tester.pumpApp(
      Scaffold(body: RepoCard(repository: repository)),
      overrides: overrides,
    );

    expect(find.byType(RowArrow), findsNothing);
  });

  group('above 200% text', () {
    final longRepository = Repository(
      id: 3,
      name: 'chronic-natural-language-date-parser',
      description: 'Chronic is a natural language date parser in Ruby.',
      language: 'Ruby',
      stars: 3200,
      updatedAt: now.subtract(const Duration(days: 4)),
      isFork: false,
      htmlUrl: 'https://github.com/mojombo/chronic',
    );

    Future<void> pumpCard(WidgetTester tester, {VoidCallback? onTap}) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 3.1;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: RepoCard(onTap: onTap, repository: longRepository),
          ),
        ),
        overrides: overrides,
      );
    }

    testWidgets('the stars and arrow sit below full-width text', (
      tester,
    ) async {
      await pumpCard(tester, onTap: () {});

      final name = find.text(longRepository.name);
      final nameBox = tester.getRect(name);
      final updatedBox = tester.getRect(find.text(l10n.repoCardUpdatedDays(4)));
      final starBox = tester.getRect(find.byIcon(Icons.star_rounded));
      final arrowBox = tester.getRect(find.byType(RowArrow));
      expect(starBox.top, greaterThanOrEqualTo(updatedBox.bottom));
      expect(arrowBox.top, greaterThanOrEqualTo(updatedBox.bottom));
      expect(starBox.left, nameBox.left);
      expect(
        tester.getSize(find.byType(RepoCard)).width - nameBox.width,
        lessThanOrEqualTo(2 * AppSpacing.xl),
      );
      expect(renderedParagraph(tester, name).maxLines, isNull);
      expect(renderedParagraph(tester, name).didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row that cannot be opened has no arrow', (tester) async {
      await pumpCard(tester);

      expect(find.byType(RowArrow), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_spacing.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/real_fonts.dart';

void main() {
  setUpAll(loadRealFonts);

  final now = DateTime(2026, 6, 15, 12);
  final overrides = [clockProvider.overrideWithValue(() => now)];
  final repositories = [
    for (final (index, (name, description, language)) in const [
      (
        'chronic',
        'Chronic is a pure Ruby natural language date parser.',
        'Ruby',
      ),
      ('god', 'Ruby process monitor', 'Ruby'),
      ('grit', 'Grit gives you object oriented read/write access.', 'Ruby'),
      ('jekyll', 'Jekyll is a blog-aware static site generator.', 'Ruby'),
      ('mustache', null, 'JavaScript'),
    ].indexed)
      Repository(
        id: index,
        name: name,
        description: description,
        language: language,
        stars: 3200,
        updatedAt: now.subtract(const Duration(days: 3)),
        isFork: false,
        htmlUrl: 'https://github.com/mojombo/$name',
      ),
  ];

  testWidgets('no repository text breaks mid-word at 310% text on a 402 pt '
      'phone', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpApp(
      Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              for (final repository in repositories)
                RepoCard(repository: repository, onTap: () {}),
            ],
          ),
        ),
      ),
      overrides: overrides,
    );

    final paragraphs = tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(RepoCard),
        matching: find.byType(RichText),
      ),
    );
    expect(paragraphs, isNotEmpty);
    for (final paragraph in paragraphs) {
      expect(
        wordsBrokenAcrossLines(paragraph),
        isEmpty,
        reason: '"${paragraph.text.toPlainText()}" splits a word.',
      );
    }
    expect(tester.takeException(), isNull);
  });
}

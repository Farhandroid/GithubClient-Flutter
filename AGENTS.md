# AGENTS.md

Rules for any AI agent working on **GithubClient-Flutter**, a Flutter port of the Android app [GithubClient](https://github.com/Farhandroid/GithubClient).

Follow every rule below on every task. If a rule conflicts with a request, say so and ask before going on.

---

## 1. Best practice, clean architecture, performance, all devices and OS

- Always use and suggest best practices for Flutter and Dart.
- Follow clean architecture with feature-first folders:
  - `features/<feature>/domain/`: entities, repository interfaces, use cases. Pure Dart only, with no Flutter or package imports.
  - `features/<feature>/data/`: DTOs, data sources, repository implementations.
  - `features/<feature>/presentation/`: screens, widgets, Riverpod notifiers and state.
  - Dependencies point inward: presentation → domain ← data.
- Think about performance in every change:
  - Use `const` constructors wherever possible.
  - Keep `build()` methods free of side effects and heavy work.
  - Rebuild only what changes, using `select` and small widgets.
  - Use lazy lists (`ListView.builder`) and cached images.
  - Don't block the UI thread; move heavy work off it.
- Think about different devices and OSes:
  - Small phones, large phones, and tablets.
  - Android and iOS differences: back navigation, safe areas, permissions, platform setup.
  - Text scaling up to 200%, and screen readers (TalkBack and VoiceOver).
- Orientation:
  - The UI must not break when the device rotates. Portrait and landscape both fit on small phones, large phones, and tablets, with no overflow, including at 200% text scale.
  - Loaded data must not reload when orientation changes. Keep the current screen, scroll position, and the data already on screen.
  - Widget tests cover both orientations and assert that rotation does not fetch again.
- Theme:
  - Every screen works in the light (white) theme and the dark theme.
  - Text, icons, surfaces, and dividers stay readable in both. Do not hardcode a color that disappears on one of them.
  - Switching theme keeps the current screen and loaded data. Do not refetch only because the theme changed.
  - Widget tests cover both themes for each screen.
- If you know of a better approach than the one requested, suggest it, but don't apply it without asking (see rule 4).

## 2. Testable code, with unit tests for everything

- Always write testable code: inject dependencies through constructors or providers, depend on interfaces, and avoid hidden globals and static state.
- Write unit tests whenever you write new code or change existing code. **Every piece of code must have unit tests.**
- Tests mirror the `lib/` structure under `test/`.
- Use `mocktail` for mocks and fakes.
- Add widget tests for screens and integration tests for main user flows.
- Don't call a task done until `flutter test` passes.
- If code can't be unit-tested as written, refactor it until it can. Ask first if the refactor is large.

## 3. Clear names, minimal comments

- Every name (variable, function, class, file) must be easy to understand and directly related to what it does.
  - Good: `fetchUserProfile`, `nonForkRepositories`, `UserListNotifier`
  - Bad: `getData`, `list2`, `Manager`, `temp`
- Avoid unclear abbreviations. Booleans read as questions: `isLoading`, `hasMorePages`.
- Write code that explains itself. **Don't write unnecessary comments.**
- Only write a comment when the code is genuinely hard to understand, and then explain *why*, not *what*.

## 4. Never decide on your own: always ask first

- Don't make any decision by yourself. **Always ask before making a decision**, including:
  - adding, removing or upgrading a package
  - choosing between architecture, state-management or design approaches
  - changing folder structure, public APIs or existing behavior
  - deleting or renaming files
  - anything not explicitly requested
- When you ask, list the options with their pros and cons, give your recommendation, and wait for the answer.

## 5. Small, feature-wise PRs and commits

- Keep every PR small and limited to one feature.
- Make each commit small and relevant. One commit has one purpose, and the message says why.
- Put related changes in the same commit. A feature, its tests, and the files that change together belong in one commit.
- Do not mix unrelated work in one commit. Split that into separate commits.
- If the changes on a branch are getting big, **tell the user immediately**.
- If a single feature gets too big for one branch, split it into separate PRs.
- Each PR must:
  - build and pass `dart format`, `flutter analyze` and `flutter test`
  - include tests for all its changes
  - have a clear title and a short description of what changed and why
- Name every branch `<type>/<NNN>-<short-name>`:
  - `type`: feature, fix, refactor, test, docs or chore (the same types as commit messages)
  - `NNN`: a 3-digit number, one higher than the highest number used so far
  - `short-name`: lowercase words joined by hyphens
  - Example: `feature/004-l10n-setup`
- To find the next number, check both of these and take the highest `NNN` + 1:
  - `gh pr list --state all --limit 500 --json headRefName`
  - `git branch -a`
  - Branches created before this rule count as `001` (`docs/design-system`) and `002` (`chore/project-structure`).
- Never reuse or skip a number. Never rename a branch after pushing it.

### Merging stacked PRs

- Every PR must end up in develop. A PR merged into another feature branch is not done until that branch reaches develop.
- Bottom-up (recommended): merge the bottom PR into develop, delete its branch, confirm the next PR's base switched to develop, then merge the next.
- Top-down: merge each PR into the branch below it, and merge the bottom PR into develop LAST.
- Never mix the two. After merging, check that develop contains the expected files.

## 6. Always state the downsides

- Whenever you suggest or implement something, **always mention its downsides** if there are any: trade-offs, risks, performance or maintenance costs, platform limitations, or known issues.
- Never present an approach as having no downsides unless that is true.

## 7. Check formatting and lint issues

- After every code change, and before every commit or PR, run:
  1. `dart format .` to fix formatting
  2. `flutter analyze` to check for lint issues
- Fix **every** formatting issue and lint warning before calling a task done. Zero issues is the standard.
- Follow the project's lint rules in `analysis_options.yaml` (`very_good_analysis`).
- Don't suppress a lint rule (`// ignore:`, `// ignore_for_file:`) or change `analysis_options.yaml` without asking first. If a suppression is really needed, explain why and wait for approval.
- If generated files (`*.g.dart`, `*.freezed.dart`) are out of date, regenerate them with `build_runner`. Don't edit them by hand.
- Report what you ran and the result, for example: "format: 0 changes, analyze: 0 issues, tests: 42 passed".

## 8. Follow the design system

- All UI follows `docs/design_system.md`: colors, text styles, spacing, radius, sizes, components, localization, copy and required tests.
- Never hardcode a color, font size, spacing, radius or user-facing string in a widget.
- If something is not defined there, ask before adding it. If a design change is agreed, update `docs/design_system.md` in the same PR.

## 9. Review the code before every push

Before **every** `git push`, review your own changes thoroughly, the way a strict PR reviewer would. Push only when the review finds no issues.

1. Look at the full change against the base branch: `git diff <base>...HEAD` and `git log <base>..HEAD`. Read every changed file in full, not just the diff hunks.
2. Check each of these:
   - **Correctness:** logic errors, edge cases (empty, null, errors, very long text), race conditions and concurrent calls, async code that can hang or leak, resources that aren't disposed.
   - **Architecture:** clean architecture layers and dependency direction, no business logic in widgets.
   - **Rules:** every rule in this file and in `docs/design_system.md`; no hardcoded colors, sizes, spacing or user-facing strings.
   - **Tests:** every new or changed class is tested, tests check behavior (not just that something renders), failure paths are covered, no test touches the network, and cleanup is failure-safe (`addTearDown`).
   - **UI:** what the user sees matches what it does (e.g. no "tap me" affordance on something that can't be tapped); light and dark themes; portrait and landscape; 200% text scale; accessibility.
   - **Code quality:** clear names, no dead code, no duplication, no unnecessary or repeated comments, no unexplained lint suppressions.
   - **Performance:** no unnecessary rebuilds, no heavy work in `build()`, lazy lists.
   - **Security:** everything in rule 10.
   - **Git:** commits are small and correctly scoped, messages are clear, no `Co-authored-by` trailers, the branch name follows rule 5, and the PR is still small.
3. Run all the checks from rule 7 and the tests. Run tests with coverage and fill in the Test coverage section of the PR description.
4. If you find any issue, fix it (in the commit it belongs to, or as a new commit if the branch is already pushed), then review again from step 1.
5. Push only when a full review finds no issues. If an issue can't be fixed, do **not** push: tell the user what it is and why.
6. When you report the push, list what you reviewed and confirm that no issues remain. Never skip this review, even for small or docs-only changes.

## 10. Security

Treat security as a requirement, not a later step. If a change touches any of these areas, say so in the PR under "Downsides and risks".

- **Secrets never go in the repo.** No API tokens, keys, passwords or signing files in code, commits, tests, CI logs or screenshots.
  - The GitHub token belongs in the BFF (server side). If the app ever needs a build-time value, pass it with `--dart-define-from-file` from a file that is in `.gitignore`.
  - BFF: the token is read only from SSM by the Lambda; never in code, logs, responses or the app.
  - Keep `.env*`, `key.properties`, `*.jks`, `*.keystore`, `*.p12` and `*.mobileprovision` in `.gitignore`.
  - If a secret is ever committed, **stop immediately and tell the user**. The secret must be revoked and rotated; removing it in a later commit is not enough.
- **Network:** HTTPS only. Never allow cleartext traffic (Android `usesCleartextTraffic`, iOS ATS exceptions). Set timeouts on every request. Never disable certificate checks, not even for debugging.
- **Untrusted data:** treat every API response as untrusted. Parse defensively (missing fields, wrong types, nulls), never crash on bad data, and never build URLs or file paths from raw input without validating them.
- **WebView:** load only `https://github.com` pages. Block navigation to other hosts (open them in the external browser instead), keep JavaScript channels off, and don't expose any app data to web content.
- **Logging:** no tokens, headers with credentials or personal data in logs. Only log in debug builds (`kDebugMode`). User-facing errors never show exceptions, status codes or stack traces (design doc §9).
- **Local storage:** only cache public data (users, repos). Anything sensitive goes in `flutter_secure_storage`, never in plain files, shared preferences or an unencrypted database.
- **Dependencies:** ask before adding any package. Prefer packages from verified publishers with good pub.dev scores and recent releases. Keep them up to date, and never use a package with a known vulnerability.
- **CI:** give workflows the least permissions they need (`permissions: contents: read` by default). Pin actions to exact versions. Use GitHub Actions secrets for any secret, and never print them.
- **Release builds:** build with `--obfuscate --split-debug-info`, and keep signing keys and debug symbols out of the repo.

---

## Commands

```bash
dart format .
dart format --set-exit-if-changed .   # CI check: fails if anything is unformatted
flutter analyze
flutter test
flutter test --coverage
flutter test --coverage && bash tool/coverage_summary.sh
flutter test integration_test
dart run build_runner build --delete-conflicting-outputs

# BFF, from bff/
npm ci
npm run lint
npm run typecheck
npm test
sam validate --lint
sam build
```

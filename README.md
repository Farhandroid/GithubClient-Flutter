# GithubClient Flutter

A Flutter port of my native Android [GithubClient](https://github.com/Farhandroid/GithubClient) app: browse GitHub users, their profiles and repositories, through an AWS Lambda BFF that keeps the GitHub token off the device.

[![CI](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/ci.yml?query=branch%3Adevelop)
[![Integration](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/integration.yml/badge.svg?event=pull_request)](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/integration.yml)
![Flutter 3.50.1](https://img.shields.io/badge/Flutter-3.50.1-0B6B63?logo=flutter)
![Platforms: Android | iOS](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-0B6B63)

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/ios-list-dark.png">
    <img alt="User list: a People heading above cards with each user's avatar and login" src="docs/screenshots/ios-list-light.png" width="220">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/ios-profile-dark.png">
    <img alt="Profile of mojombo: avatar, name, follower counts and the repository list" src="docs/screenshots/ios-profile-light.png" width="220">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/ios-repo-dark.png">
    <img alt="Repository mojombo/god: a header with the name and owner above the GitHub page in a web view" src="docs/screenshots/ios-repo-light.png" width="220">
  </picture>
</p>

## Highlights

- **Native-to-Flutter port** of an Android app (Hilt, ViewModel, Retrofit) to Riverpod, `dio` and `go_router`, with clean architecture by feature.
- **AWS BFF** (API Gateway, Lambda, SAM): the GitHub token lives in SSM Parameter Store and never reaches the app.
- **Accessibility to WCAG 2.2 AA**: screen names, status announcements, large text and Bold Text, audited in [docs/accessibility.md](docs/accessibility.md).
- **Night + Day design system**: one layout, two themes, and every color, size and string defined in [docs/design_system.md](docs/design_system.md).
- **Tests and CI on Android and iOS**: unit, widget and accessibility tests on every pull request, plus an on-device integration test on an Android emulator and an iPhone simulator.
- **AI-assisted workflow** with written agent rules in [AGENTS.md](AGENTS.md): tests for every change, small numbered pull requests and a self-review before every push.

<details>
<summary>Features</summary>

- User list with infinite scroll. The next page loads when the remaining scroll distance is at most one screen, using `next_since` from the BFF.
- Profile screen. Forks are hidden. The remaining repositories are sorted by last update, newest first. The BFF returns at most 100 repositories.
- Repository detail in a WebView. `https://github.com` stays in the WebView. Other `https` links open in the browser. Any other URL is blocked.
- Loading skeletons use a shimmer, which stops when the platform asks to reduce motion.
- A rate limit shows a countdown and can be retried when the reset time has passed.
- Light and dark themes follow the platform brightness.
- Layouts change with the window width: compact below 600, medium from 600 to below 840, and expanded from 840. The user list is two columns from 840. The profile header sits beside the repositories from 840.

</details>

## Screenshots

### Android

| | List | Profile | Repository |
| --- | --- | --- | --- |
| **Light** | <img alt="Android user list, light theme" src="docs/screenshots/android-list-light.png" width="220"> | <img alt="Android profile of mojombo, light theme" src="docs/screenshots/android-profile-light.png" width="220"> | <img alt="Android repository mojombo/god, light theme" src="docs/screenshots/android-repo-light.png" width="220"> |
| **Dark** | <img alt="Android user list, dark theme" src="docs/screenshots/android-list-dark.png" width="220"> | <img alt="Android profile of mojombo, dark theme" src="docs/screenshots/android-profile-dark.png" width="220"> | <img alt="Android repository mojombo/god, dark theme" src="docs/screenshots/android-repo-dark.png" width="220"> |

### iOS

| | List | Profile | Repository |
| --- | --- | --- | --- |
| **Light** | <img alt="iOS user list, light theme" src="docs/screenshots/ios-list-light.png" width="220"> | <img alt="iOS profile of mojombo, light theme" src="docs/screenshots/ios-profile-light.png" width="220"> | <img alt="iOS repository mojombo/god, light theme" src="docs/screenshots/ios-repo-light.png" width="220"> |
| **Dark** | <img alt="iOS user list, dark theme" src="docs/screenshots/ios-list-dark.png" width="220"> | <img alt="iOS profile of mojombo, dark theme" src="docs/screenshots/ios-profile-dark.png" width="220"> | <img alt="iOS repository mojombo/god, dark theme" src="docs/screenshots/ios-repo-dark.png" width="220"> |

### Large text

<p>
  <img alt="iOS profile at the largest accessibility text size, light theme: repository rows stacked, with the stars and arrow below the full-width text" src="docs/screenshots/ios-profile-large-text-light.png" width="220">
  <img alt="iOS profile at the largest accessibility text size, dark theme: repository rows stacked, with the stars and arrow below the full-width text" src="docs/screenshots/ios-profile-large-text-dark.png" width="220">
</p>

At the largest iOS text size, rows stack so text gets the full width and no word breaks mid-word.

### Tablet

<p>
  <img alt="Android tablet in landscape, light theme: the user list in two columns" src="docs/screenshots/android-list-tablet-light.png" width="420">
  <img alt="Android tablet in landscape, dark theme: the user list in two columns" src="docs/screenshots/android-list-tablet-dark.png" width="420">
</p>

## Architecture

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/architecture-dark.png">
  <img alt="Architecture: the Flutter app's data layer calls the BFF over HTTPS, where a throttled API Gateway HTTP API invokes a TypeScript Lambda that reads the GitHub token from SSM Parameter Store, logs to CloudWatch and calls the GitHub REST API with an ETag cache." src="docs/images/architecture-light.png">
</picture>

Each feature has presentation, domain and data layers; presentation and data depend on domain, and domain is pure Dart. The data layer calls the BFF over HTTPS, and the Lambda reads the GitHub token from SSM Parameter Store before calling GitHub. The repository screen loads the github.com page directly in a WebView. The diagram's source is [docs/architecture.mmd](docs/architecture.mmd).

```text
lib/
  main.dart
  app/            app.dart, theme, router
  core/           config, network, widgets, format, extensions
  features/
    users/        domain, data, presentation
    profile/      domain, data, presentation
    repo_detail/  domain, presentation
  l10n/           app_en.arb
```

`core/` also contains `clock.dart` and `no_retry.dart`. `repo_detail` has no data layer. Routes are `/`, `/users/:login`, and `/repos/:owner/:name` (`lib/app/router/app_routes.dart`).

## Accessibility

What the app does:

- **Screen names:** every screen names its route for screen readers ("People", "<login>'s profile", the repository name and owner), and status changes such as errors, rate limits and loading another page are announced once.
- **Large text:** names wrap and long text is never cut above 130%; above 200%, user and repository rows stack so their text gets the full width.
- **Bold Text:** when the platform asks for bold text, every text style is one weight step heavier (400 → 600, 600 → 700).
- **Content language:** every semantics node is marked with the app locale (English), so screen readers use an English voice on a phone set to another language.
- **Keyboard focus:** tappable cards and rows draw a 2 dp focus ring in the primary color.

How it is enforced:

- **Guideline matrix:** every state of every screen (19 in all) runs in both themes, five window sizes and 100%, 200% and 310% text, with Bold Text at 100% and 200%, against Flutter's tap target, label and text contrast guidelines, with no layout overflow. It also checks that each state names its route once, that its labels are marked English, and that no name is cut with an ellipsis at 310%.
- **Real-font tests** load the bundled fonts and check that no login or repository word breaks mid-word at 310% on a 402 pt phone.
- **On-device integration test** walks list → profile → repository → back on an Android emulator and an iPhone simulator, checking route names, labels and tap targets on each screen.

The audit, the decisions and how each item was fixed are in [docs/accessibility.md](docs/accessibility.md).

## BFF

The app holds no GitHub token. The Lambda reads it from SSM and calls GitHub with it. GitHub's published REST limits are 5,000 requests an hour for a token and 60 an hour for an IP with no token ([GitHub docs](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)); those numbers are GitHub's, not settings in this repo.

| Method and path | Returns |
| --- | --- |
| `GET /health` | `{"status":"ok"}` |
| `GET /users` | One page of users. Optional `since`. |
| `GET /users/{login}/profile` | The profile and up to 100 repositories. |

- **One request per profile:** the app calls `GET /users/{login}/profile`; the Lambda calls GitHub twice and returns one JSON object with only the fields the app shows.
- **ETag cache:** GitHub responses are cached in memory by ETag, up to 200 entries (`bff/src/config/constants.ts`), for the life of the Lambda process.
- **Throttling:** API Gateway allows 1 request per second with a burst of 5. There is no API key, so anyone who can reach the URL can use the token's GitHub quota up to that throttle.
- **Least privilege:** the Lambda role allows only `ssm:GetParameter` on the token parameter (`bff/template.yaml`). It does not allow `kms:Decrypt`, so the parameter has to use the AWS-managed SSM key.
- **Logs:** failures log a `reason` from a fixed set, never the token, request headers or the GitHub body. The reasons are listed in [bff/README.md](bff/README.md).
- **Deploy:** AWS SAM. `bff/samconfig.toml` sets the stack name `github-client-bff`, region `ap-northeast-1` and the AWS CLI profile `github-client`, and contains no token. Operations, including reading logs and rotating the token, are in [bff/README.md](bff/README.md).

## Tech stack

| Area | Flutter | Android original |
| --- | --- | --- |
| Dependency injection | Riverpod (`flutter_riverpod`) | Hilt |
| State holders | `AsyncNotifier` | ViewModel + LiveData |
| HTTP | `dio` | Retrofit |
| Navigation | `go_router` | Navigation |
| Images | `cached_network_image` | Coil |
| Test doubles | `mocktail` | MockK |

The Android app's libraries are in [Farhandroid/GithubClient `gradle/libs.versions.toml`](https://github.com/Farhandroid/GithubClient/blob/develop/gradle/libs.versions.toml).

<details>
<summary>All dependencies</summary>

App dependencies from `pubspec.yaml`:

- `flutter` and `flutter_localizations`: the UI toolkit and generated English strings (`lib/l10n/app_en.arb`).
- `material_ui`: Material widgets. Screens import this package, not `package:flutter/material.dart`.
- `flutter_riverpod` and `riverpod_annotation`: state. User list and profile notifiers are `AsyncNotifier`s.
- `go_router`: routes.
- `dio`: HTTP client for the BFF. Timeouts are 10 seconds to connect and 20 seconds to receive.
- `cached_network_image` and `flutter_cache_manager`: avatar images.
- `webview_flutter`: the repository page.
- `url_launcher`: `https` links that are not `github.com`.
- `freezed_annotation` and `json_annotation`: DTO annotations.
- `intl`: locale formatting used by the generated localizations.

Dev dependencies:

- `build_runner`, `riverpod_generator`, `freezed`, and `json_serializable`: generate the Riverpod, Freezed, and JSON code.
- `flutter_test`: widget and unit tests.
- `integration_test` (Flutter SDK): the on-device integration test. It walks list → profile → repository → back on an emulator or simulator with fake repositories and a fake web view; the live BFF is not part of it.
- `mocktail`: test doubles.
- `fake_async`: tests that move the clock, including the rate-limit countdown.
- `very_good_analysis`: the lint rules included from `analysis_options.yaml`.
- `webview_flutter_platform_interface`: a fake WebView platform in tests.

BFF dependencies from `bff/package.json`:

- `@aws-sdk/client-ssm`: read the token parameter.
- `esbuild`: bundle the Lambda during `sam build`. It is a production dependency because that build installs production dependencies only.
- `typescript`: the Lambda source. The function runtime is Node.js 22.
- `vitest` and `@vitest/coverage-v8`: tests and coverage.
- `eslint` and `typescript-eslint`: lint.
- `@types/aws-lambda` and `@types/node`: types.

</details>

## Quality

From a full local run on this branch:

- **Flutter:** 312 unit and widget tests, plus an accessibility matrix of 1,064 cases over every screen state and an on-device integration test on Android and iOS. Line coverage is 99.7% (1507 / 1512); `bash tool/coverage_summary.sh` excludes generated files.
- **BFF:** 55 tests, 100% line coverage (667 / 667) and 100% branch coverage (244 / 244). `bff/src/dependencies.ts` is excluded because it is types only.
- **Lint:** `analysis_options.yaml` includes `package:very_good_analysis/analysis_options.yaml`.

CI (`.github/workflows/ci.yml`) runs on every pull request and every push to `develop`. The Flutter job generates localizations and code, then runs `dart format --set-exit-if-changed`, `flutter analyze` and `flutter test --coverage`, and writes the coverage summary. The BFF job runs `npm run lint`, `npm run typecheck` and `npm test`. The workflow permission is `contents: read`, with no AWS credentials.

The integration workflow (`.github/workflows/integration.yml`) runs `flutter test integration_test` on every pull request on an Android emulator (ubuntu) and an iPhone simulator (macOS). Each iOS attempt stops after 12 minutes and gets one retry. Its permission is `contents: read`, and it is not a required check.

## Security

- The app sends no GitHub token. `Authorization` is removed before every BFF request (`lib/core/network/bff_api.dart`). The base URL must be `https`, with no userinfo, query, fragment or path (`lib/core/config/api_config.dart`).
- The GitHub token is an SSM SecureString, read by the Lambda at runtime. It is not in the repo, the app, a response or a log.
- Debug HTTP logs omit headers and bodies. Screens show localized messages; the design system forbids raw exceptions, status codes and stack traces.
- Android does not set `usesCleartextTraffic`. iOS has no App Transport Security exception.
- The WebView loads only `https://github.com`. JavaScript is enabled so that page can run, and the app registers no JavaScript channel.
- Deploys use the AWS CLI profile `github-client`, an IAM Identity Center SSO session with short-lived credentials. This repo and GitHub Actions contain no AWS access keys.
- `.gitignore` ignores `.env*`, `env/*.json`, `key.properties`, `*.jks`, `*.keystore`, `*.p12` and `*.mobileprovision`.
- Third-party actions are pinned to commit SHAs, with the version as a comment. Dependabot (`.github/dependabot.yml`) opens one pull request each week that updates every action with a new release.

## How it was built

AI agents work in this repo under [AGENTS.md](AGENTS.md). The rules require clean architecture, tests for every change, no decision without approval, small numbered pull requests, a self-review before every push, and the security rules above. Each pull request description lists the changes, how to test, checks, test coverage, downsides and risks, and every decision made, each checked against the code. I review and merge every pull request. The ruleset on `develop` and `main` requires a pull request and a passing `analyze_and_test` check.

## Getting started

Open this directory in the IDE, not `android/`.

```bash
flutter pub get
dart run build_runner build
flutter run
```

Generated `*.g.dart`, `*.freezed.dart` and `lib/l10n/app_localizations*.dart` files are not committed. Run `build_runner` again after every pull. Flutter generates the localization files because `pubspec.yaml` sets `flutter: generate: true`.

The app calls the deployed BFF at `https://80r0confq7.execute-api.ap-northeast-1.amazonaws.com` (`lib/core/config/api_config.dart`). No token and no local setup are needed to run it.

## Roadmap

Not built yet:

- An AI profile summary from the BFF, using Amazon Bedrock.
- An offline cache of users and repositories.
- A deploy permission set narrower than AdministratorAccess.
- CI deploys with GitHub OIDC, so GitHub Actions can deploy without long-lived AWS keys.

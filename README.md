# GithubClient Flutter

A Flutter port of my native Android [GithubClient](https://github.com/Farhandroid/GithubClient) app, with an AWS Lambda BFF, clean architecture, Riverpod and an accessibility-first design system.

[![CI](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/Farhandroid/GithubClient-Flutter/actions/workflows/ci.yml?query=branch%3Adevelop)

## Features

- User list with infinite scroll. The next page loads when the remaining scroll distance is at most one screen, using `next_since` from the BFF.
- Profile screen. Forks are hidden. The remaining repositories are sorted by last update, newest first. The BFF returns at most 100 repositories.
- Repository detail in a WebView. `https://github.com` stays in the WebView. Other `https` links open in the browser. Any other URL is blocked.
- Loading skeletons use a shimmer, which stops when the platform asks to reduce motion.
- A rate limit shows a countdown and can be retried when the reset time has passed.
- Light and dark themes follow the platform brightness.
- Layouts change with the window width: compact below 600, medium from 600 to below 840, and expanded from 840. The user list is two columns from 840. The profile header sits beside the repositories from 840.
- Text scale of 200% is part of the layout rules in [docs/design_system.md](docs/design_system.md), and the widget tests check it.
- User rows, avatars, and repository cards expose semantics labels for screen readers.
- Android and iOS.

## Architecture

Arrows inside the app show which layer may depend on which: presentation depends on domain, and data depends on domain. The app calls the BFF from the data layer. The Lambda reads the GitHub token from SSM Parameter Store.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/architecture-dark.png">
  <img alt="Architecture: the Flutter app's data layer calls the BFF over HTTPS, where a throttled API Gateway HTTP API invokes a TypeScript Lambda that reads the GitHub token from SSM Parameter Store, logs to CloudWatch and calls the GitHub REST API with an ETag cache." src="docs/images/architecture-light.png">
</picture>

The diagram's source is [docs/architecture.mmd](docs/architecture.mmd).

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

The Android app's libraries are in [Farhandroid/GithubClient `gradle/libs.versions.toml`](https://github.com/Farhandroid/GithubClient/blob/develop/gradle/libs.versions.toml). This port uses the Flutter packages in the right column.

| Android | Flutter |
| --- | --- |
| Hilt | Riverpod (`flutter_riverpod`) |
| ViewModel + LiveData | `AsyncNotifier` |
| Retrofit | `dio` |
| Navigation | `go_router` |
| MockK | `mocktail` |
| Coil | `cached_network_image` |

## BFF

The app does not hold a GitHub token. The Lambda reads the token from SSM and calls GitHub with it. GitHub's published REST limits are 5,000 requests an hour for a token and 60 an hour for an IP with no token ([GitHub docs](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)). Those numbers are GitHub's, not settings in this repo.

The profile screen needs the user and that user's repositories. The app makes one request, `GET /users/{login}/profile`. The Lambda calls GitHub twice and returns one JSON object. User and repository JSON keep only the fields the app shows.

GitHub responses are cached in memory by ETag, up to 200 entries (`bff/src/config/constants.ts`). The cache lives in the Lambda process.

| Method and path | Role |
| --- | --- |
| `GET /health` | `{"status":"ok"}` |
| `GET /users` | One page of users. Optional `since`. |
| `GET /users/{login}/profile` | Profile and up to 100 repositories. |

The Lambda role allows only `ssm:GetParameter` on the token parameter (`bff/template.yaml`). It does not allow `kms:Decrypt`, so the parameter has to use the AWS-managed SSM key. API Gateway throttles the HTTP API at 1 request per second, with a burst of 5. There is no API key. Anyone who can reach the URL can use the token's GitHub quota up to that throttle.

Failure logs add a `reason` from a fixed set. The log does not include the token, request headers, or the GitHub body. The list of reasons is in [bff/README.md](bff/README.md).

The stack is deployed with AWS SAM. `bff/samconfig.toml` sets the stack name `github-client-bff`, region `ap-northeast-1`, and the AWS CLI profile `github-client`. It does not contain the token. Operations, including how to read logs and rotate the token, are in [bff/README.md](bff/README.md).

## Tech stack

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

## Quality

Fresh local runs on this branch:

- Flutter: 141 tests, 97.9% line coverage (1046 / 1068). `bash tool/coverage_summary.sh` excludes generated files.
- BFF: 48 tests, 100% line coverage (637 / 637) and 100% branch coverage (225 / 225). `bff/src/dependencies.ts` is excluded because it is types only.

`analysis_options.yaml` includes `package:very_good_analysis/analysis_options.yaml`.

CI (`.github/workflows/ci.yml`) runs on every pull request and on every push to `develop`. The Flutter job generates localizations and code, then runs `dart format --set-exit-if-changed`, `flutter analyze`, and `flutter test --coverage`, and writes the coverage summary. The BFF job runs `npm run lint`, `npm run typecheck`, and `npm test`. The workflow permission is `contents: read`. It has no AWS credentials.

The integration workflow (`.github/workflows/integration.yml`) runs `flutter test integration_test` on every pull request on an Android emulator (ubuntu) and an iPhone simulator (macOS). Its permission is `contents: read`, and it is not a required check. The iOS job stops each test attempt after 12 minutes, runs the test a second time if the first attempt fails or is stopped, and times out after 35 minutes.

The layout, color, type, and accessibility rules are in [docs/design_system.md](docs/design_system.md).

## Security

- The app sends no GitHub token. `Authorization` is removed before every BFF request (`lib/core/network/bff_api.dart`). The base URL must be `https`, with no userinfo, query, fragment, or path (`lib/core/config/api_config.dart`).
- The GitHub token is an SSM SecureString. The Lambda reads it at runtime. It is not in the repo, the app, a response, or a log.
- Debug HTTP logs omit headers and bodies. Screens show localized messages. The design system forbids raw exceptions, status codes, and stack traces.
- Android does not set `usesCleartextTraffic`. iOS has no App Transport Security exception.
- The WebView loads only `https://github.com`. JavaScript is enabled so that page can run. The app does not register a JavaScript channel.
- The Lambda role is only `ssm:GetParameter` on one parameter.
- Deploys use the AWS CLI profile `github-client`, which is an IAM Identity Center SSO session (short-lived credentials). This repo and GitHub Actions do not contain AWS access keys.
- `.gitignore` ignores `.env*`, `env/*.json`, `key.properties`, `*.jks`, `*.keystore`, `*.p12`, and `*.mobileprovision`.
- Third-party actions are pinned to commit SHAs, with the version as a comment. Dependabot (`.github/dependabot.yml`) opens one pull request each week that updates every action with a new release.

## How it was built

AI agents work in this repo under [AGENTS.md](AGENTS.md). Those rules require clean architecture, tests for every change, no decision without approval, small numbered pull requests, a self-review before every push, and the security rules above. Each pull request description lists the changes, how to test, checks, test coverage, downsides and risks, and every decision made, each checked against the code. I review and merge every pull request. The ruleset on develop and main requires a pull request and a passing analyze_and_test check.

## Getting started

Open this directory in the IDE, not `android/`.

```bash
flutter pub get
dart run build_runner build
flutter run
```

Generated `*.g.dart`, `*.freezed.dart`, and `lib/l10n/app_localizations*.dart` files are not committed. Run `build_runner` again after every pull. Flutter generates the localization files because `pubspec.yaml` sets `flutter: generate: true`.

The app calls the deployed BFF at `https://80r0confq7.execute-api.ap-northeast-1.amazonaws.com` (`lib/core/config/api_config.dart`). No token and no local setup are required to run it.

## Roadmap

Not built yet:

- Screenshots: Android and iOS, light and dark, for the user list, profile, and repository detail.
- An AI profile summary from the BFF, using Amazon Bedrock.
- An offline cache of users and repositories.
- A deploy permission set narrower than AdministratorAccess.
- CI deploys with GitHub OIDC, so GitHub Actions can deploy without long-lived AWS keys.

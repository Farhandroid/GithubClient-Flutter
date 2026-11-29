# github_client_flutter

A new Flutter project.

## Setup

```bash
flutter pub get
dart run build_runner build
flutter run
```

The app talks only to its BFF at
`https://80r0confq7.execute-api.ap-northeast-1.amazonaws.com`.
The BFF holds the GitHub token. This app sends no token and no
`Authorization` header. See [bff/README.md](bff/README.md).

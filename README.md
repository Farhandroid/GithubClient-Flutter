# github_client_flutter

A new Flutter project.

## Setup

```bash
flutter pub get
dart run build_runner build
flutter run
```

The app calls GitHub's public API at `https://api.github.com` unless a
BFF URL is set. That public API allows 60 requests per hour for each IP
address. This build sends no token and no `Authorization` header.

To call the BFF instead, copy the example and put the API URL in it:

```bash
cp env/bff.example.json env/bff.json
flutter run --dart-define-from-file=env/bff.json
```

`env/bff.json` is gitignored. Leave `BFF_BASE_URL` empty, or omit the
file, and the app keeps using the public GitHub API. The URL must be
`https`.

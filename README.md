# github_client_flutter

A new Flutter project.

## Setup

```bash
flutter pub get
dart run build_runner build
flutter run
```

The app calls GitHub's public API at `https://api.github.com`. That API
allows 60 requests per hour for each IP address. A token or a
backend-for-frontend comes in a later change. This build sends no token
and no `Authorization` header.

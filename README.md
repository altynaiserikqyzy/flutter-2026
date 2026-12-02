# Users — a Flutter REST client

A multi-screen Flutter mobile application (`week_12/`) for browsing and managing user profiles from a REST API with offline JSON caching and secure token storage.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it
    cd week_12
    flutter pub get
    flutter run --dart-define=USE_FAKES=true        # no network needed
    flutter run --dart-define-from-file=env/prod.json

Release APK (arm64): see **Releases** → `v1.0.1` (`Users v1.0.1 (1.0.1+2)`) — install on any Android phone.

## Architecture (five lines)
- `week_12/lib/features/<name>/` — screen, ChangeNotifier, repository, per feature (`users`, `settings`, `auth`)
- `week_12/lib/core/api/` — ApiClient: `Uri.https`, 10 s timeout, sealed `ApiException`
- repositories behind `UserRepository` interface; `FakeUserRepository` for tests and demo mode
- storage: `SharedPreferencesAsync` (settings), `FlutterSecureStorage` (auth token), local `users.json` file cache
- `flutter test`: 10 tests — models, error mapping, offline cache fallback, and widget tests

## Team
| Area | Owner | Reviewer |
|---|---|---|
| Users, Offline Cache & Release (`kz.altynai.users`) | Altynai Rgalbekova | Self / Course Peer |
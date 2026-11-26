# Practice 12 — Survive a Restart

Continuation of Practice 11 with persistent settings, secure fake sign-in, offline user caching, profile photo selection and external contact links.

## Run

```sh
flutter pub get
dart format .
flutter analyze
flutter run
```

Demo sign-in is prefilled; any password with at least eight characters succeeds. The token is kept in secure storage and attached to API requests by `ApiClient`. Settings load before the first frame. Users are cached in the application Documents directory and shown with an offline banner when loaded from cache.

See [NOTES.md](NOTES.md) for the package review, dependency caret explanation and storage/permission discussion.

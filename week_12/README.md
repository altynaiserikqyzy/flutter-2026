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

rgalbekovaaltynai@MacBook-Air-Rgalbekova week_12 % dart format .
Formatted 30 files (0 changed) in 0.09 seconds.
rgalbekovaaltynai@MacBook-Air-Rgalbekova week_12 % ./tool/check_layers.sh
rgalbekovaaltynai@MacBook-Air-Rgalbekova week_12 % flutter analyze
Analyzing week_12...                                                    
No issues found! (ran in 1.7s)
rgalbekovaaltynai@MacBook-Air-Rgalbekova week_12 % flutter test
00:04 +10: All tests passed!                                                                                                       
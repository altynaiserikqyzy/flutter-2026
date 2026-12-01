# Practice 12 Notes

## Package review

1. `shared_preferences` — publisher: flutter.dev; latest checked: 2.5.6; platforms: Android, iOS, Linux, macOS, web, Windows; pub points: 160; inspect open issues before release; platform implementations are transitive dependencies; example: `SharedPreferencesAsync` reads settings asynchronously. Verdict: suitable for noncritical settings such as theme and city, never for credentials.
2. `flutter_secure_storage` — publisher: steenbakker.dev; latest checked: 11.2.0; platforms: Android, iOS, macOS, Windows, Linux, web; pub points and current issue count should be rechecked on pub.dev before submission; platform storage implementations are dependencies; example: write/read/delete on a `FlutterSecureStorage`. Verdict: appropriate for the fake auth token because it uses platform secure storage.
3. `path_provider` — publisher: flutter.dev; latest checked: 2.1.6; platforms: Android, iOS, Linux, macOS, Windows; pub points: 160; inspect platform issues before release; native platform implementations are dependencies; example: `getApplicationDocumentsDirectory()`. Verdict: appropriate for a persistent app-owned JSON file.
4. `image_picker` — publisher: flutter.dev; latest checked: current release must be confirmed on pub.dev; platforms: Android, iOS and desktop with limitations; review open issues for platform picker regressions; platform implementations are dependencies; example: `ImagePicker().pickImage(...)`. Verdict: suitable for gallery and camera selection when cancel (`null`) is handled.
5. `permission_handler` — publisher and current release must be confirmed on pub.dev; platforms: Android, iOS, macOS, web, Windows; check open issues and native setup requirements; platform implementations are dependencies; example: `Permission.camera.request()`. Verdict: suitable for runtime camera permission flow, provided all statuses are handled.
6. `url_launcher` — publisher and current release must be confirmed on pub.dev; platforms include Android, iOS, web and desktop; review platform issue tracker before release; platform implementations are dependencies; example: `launchUrl(Uri(scheme: 'mailto', path: email))`. Verdict: suitable for launching email, phone and web handlers when its boolean result is checked.

The exact latest release, pub points, issue count, publisher, supported platforms and dependency list can change. The values marked for confirmation are deliberately left for a live check at the defence rather than guessed. The dependencies in `pubspec.yaml` are compatible-version ranges; `pubspec.lock` records the exact resolved versions.

## Caret and lockfile

The caret (`^`) accepts compatible releases up to, but not including, the next breaking major version (for example, `^1.2.0` accepts `>=1.2.0 <2.0.0`). Without the caret, `http: 1.2.0` pins exactly that version, so newer compatible versions are unavailable to the solver. Commit `pubspec.lock` for this application so machines and CI use the same resolved dependency graph.

## Storage and platform answers

If `prefs.setString('token', ...)` were used, the token would be stored as ordinary preferences (Android preferences/DataStore or iOS `NSUserDefaults`, in the app's private data). It is not encrypted as a secret and may be exposed through a device backup, a rooted/compromised device, or someone with filesystem access. Use Keychain/Keystore-backed secure storage instead.

iOS Keychain items may remain after uninstall and can be available again after reinstall with the same app identity; do not assume uninstall clears a token. Android secure-storage encryption depends on a Keystore key; removing the device lock screen can invalidate keys on some devices, making encrypted data unreadable. Treat these as platform/device behavior to verify for the supported OS versions.

For iOS camera access, add `NSCameraUsageDescription`; for gallery access add `NSPhotoLibraryUsageDescription`. On iOS, camera denial is not always permanently denied after the first No; after the user denies again, the OS generally stops showing the prompt and reports denied/permanently denied depending on plugin/OS mapping. Photo authorization has the additional `limited` state (alongside authorized, denied and restricted). On Android, request camera permission only when Take photo is tapped. `permanentlyDenied` opens the app settings dialog; gallery selection uses the system picker.

## Run from the repository root

```sh
cd week_12
flutter pub get
dart format .
flutter analyze
flutter run
```

The token is never written to preferences or printed in logs. The detail screen's debug action copies it only after an explicit tap.
In the old version of UsersModel that created its own repository internally, the Arrange step cannot be written because there is no constructor parameter to inject FakeUserRepository(fail: true).
## Extracted Widgets vs Helper Methods
A separate `StatelessWidget` class can have a `const` constructor, has its own rebuild scope so parent rebuilds don't recreate it, appears in Flutter DevTools, and can be tested in isolation — none of which a `_build...()` method can do.
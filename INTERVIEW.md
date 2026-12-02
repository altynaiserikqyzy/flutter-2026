# Interview Preparation — Practice 15

## Junior Flutter Question Bank (20 Questions)

### 1. StatelessWidget vs StatefulWidget
A `StatelessWidget` is an immutable widget whose configuration depends only on the constructor arguments passed to it, whereas a `StatefulWidget` pairs with a mutable `State` object that persists across rebuilds. In our app, `StatusMessage` and `UserDetailScreen` are `StatelessWidget`s, while `LoginScreen` and `UsersScreen` are `StatefulWidget`s because they manage `TextEditingController`s or trigger initial loading in `initState`. Even when a `StatefulWidget` rebuilds because its parent changed, Flutter reuses the existing `State` instance as long as the widget type and `Key` remain the same.

### 2. BuildContext
`BuildContext` is a handle to the exact location of a widget inside Flutter's element tree. We use it in `UsersScreen` and `UserList` to read inherited dependencies like `Theme.of(context)`, `Navigator.of(context)`, and `context.watch<UsersModel>()`. Calling `Navigator` or `ScaffoldMessenger` with a `BuildContext` that sits above the `MaterialApp` or `Scaffold` fails at runtime because the lookup walks strictly upward through ancestor elements.

### 3. Widget Lifecycle (`initState`, `build`, `dispose`)
`initState` runs once when the `State` object is inserted into the tree, `build` runs whenever the widget needs to render, and `dispose` runs permanently when the widget is removed. In `UsersScreen`, we trigger `unawaited(context.read<UsersModel>().load())` inside `initState`, and in `LoginScreen`, we release our email and password `TextEditingController`s inside `dispose`. Because `build` can execute dozens of times per second during animations or scrolling, putting network calls directly inside `build` causes infinite request loops.

### 4. ChangeNotifier vs ValueNotifier *
`ChangeNotifier` is a class from `foundation.dart` that notifies registered listeners whenever `notifyListeners()` is called, while `ValueNotifier<T>` is a specialized subclass holding a single value that notifies automatically when `.value` changes. We use `ChangeNotifier` in `UsersModel` (`lib/features/users/users_model.dart`) and `SettingsModel` because a single screen state combines multiple fields like `users`, `isLoading`, `error`, and `fromCache`. Unlike streams, `ChangeNotifier` does not buffer events or close automatically, so `ChangeNotifierProvider` calls `dispose()` on it when leaving the widget subtree.

### 5. setState vs Provider
`setState` marks a single `StatefulWidget`'s `Element` dirty to rebuild its local subtree, whereas `Provider` uses `InheritedWidget` under the hood to share state across multiple screens without prop drilling. In `Users App`, we keep ephemeral UI toggles like `_obscureText` in `LoginScreen` inside `setState`, while shared domain state (`UsersModel`, `AuthModel`, `SettingsModel`) lives in `MultiProvider` above `MaterialApp`. Calling `setState` after an async gap without checking `mounted` throws an exception, whereas decoupling business logic into a `ChangeNotifier` keeps network state independent of widget lifecycle.

### 6. FutureBuilder vs ChangeNotifier + Provider
`FutureBuilder` manages the lifecycle of a single `Future` inside a widget, while a `ChangeNotifier` with `Provider` manages repeatable actions like pull-to-refresh, retries, and cached fallbacks. In `UsersScreen`, we chose `UsersModel` (`ChangeNotifier`) instead of `FutureBuilder` because we need to preserve previously loaded users when a refresh fails and display a cached `MaterialBanner`. If you pass a newly created `Future` directly into `FutureBuilder.future` inside `build()`, every parent rebuild restarts the network request from scratch.

### 7. async / await and the Dart Event Loop
Dart runs on a single-threaded event loop where synchronous code executes to completion before pending microtasks and event queue callbacks (like I/O or timers) are processed. In `HttpUserRepository.getAll()` (`lib/features/users/data/http_user_repository.dart`), `await` suspends the function while `ApiClient` waits for the HTTP response without blocking UI frame rendering. If an `async` function does not `await` a failing `Future`, any exception thrown inside that unawaited `Future` becomes an unhandled asynchronous error unless caught inside the function itself.

### 8. unawaited() in `initState`
`unawaited()` from `dart:async` explicitly signals to the Dart analyzer and reader that we are intentionally firing a `Future` without awaiting its completion. We use `unawaited(context.read<UsersModel>().load())` inside `UsersScreen.initState()` because `initState` must remain synchronous and cannot be marked `async`. The safety of `unawaited` here relies on `UsersModel.load()` catching all `ApiException`s internally so no uncaught error escapes into the root zone.

### 9. MultiProvider and Dependency Injection
`MultiProvider` is syntactic sugar that nests multiple `Provider` widgets cleanly without deep pyramid indentation. In `lib/main.dart`, we instantiate `ApiClient`, `UsersCache`, `HttpUserRepository`, and `FlutterSecureStorage` once and inject them into `SettingsModel`, `AuthModel`, and `UsersModel` via constructor parameters. This constructor injection lets us swap `HttpUserRepository` for `FakeUserRepository` via `--dart-define=USE_FAKES=true` without touching any screen code.

### 10. `context.watch` vs `context.read` vs `context.select` *
`context.watch<T>()` subscribes the widget to rebuild whenever `T` notifies, `context.read<T>()` fetches `T` once without subscribing, and `context.select<T, R>()` rebuilds only when a specific projected value `R` changes. In `UsersScreen.build()`, we use `context.watch<UsersModel>()` to render loading, error, or list states, whereas inside `onPressed` callbacks and `initState` we strictly use `context.read<UsersModel>()`. Calling `context.watch()` inside an `onPressed` callback throws a `Provider` assertion error because event handlers execute outside the build phase.

### 11. `Uri.https` vs String Concatenation
`Uri.https` constructs a properly encoded `Uri` from an authority, unencoded path, and query parameter map instead of manually concatenating strings. In `ApiClient` (`lib/core/api/api_client.dart`), we use `Uri.https` so special characters in query parameters or path segments are percent-encoded automatically. Manual string interpolation like `'$baseUrl/users/$id'` breaks silently when parameters contain spaces, slashes, or reserved characters like `&` and `?`.

### 12. Timeouts and `http.Client` Lifecycle
Network calls on mobile devices can hang indefinitely on poor cellular connections unless bounded by an explicit `.timeout()` and executed through a reusable `http.Client`. In `ApiClient`, every request applies a 10-second timeout (`Duration(seconds: 10)`) and uses an injected `http.Client` that stays open across requests instead of opening a new socket per call. In unit tests, injecting `MockClient` from `package:http/testing.dart` lets us simulate `TimeoutException` and custom HTTP status codes deterministically without touching the network.

### 13. Sealed Exception Hierarchy (`sealed class ApiException`)
A `sealed class` restricts its direct subclasses to the same library, allowing the Dart compiler to verify exhaustive pattern matching in `switch` expressions. In `lib/core/api/api_exceptions.dart`, `ApiException` is sealed with subclasses `OfflineException`, `ServerErrorException`, `RequestFailedException`, and `BadResponseException`. When `UsersScreen` switches on `model.error`, adding a new exception subtype in the future immediately triggers a compile-time error until every UI handler is updated.

### 14. JSON Parsing (`int` vs `double` and `TypeError`)
`jsonDecode` returns dynamic maps where JSON numbers without decimals decode as `int` and numbers with decimals decode as `double`, causing a runtime `TypeError` if cast directly to the wrong numeric type. In `User.fromJson` (`lib/features/users/models/user.dart`), we validate field types explicitly and map any `TypeError` or `FormatException` inside `HttpUserRepository` to `BadResponseException`. Using `(json['rating'] as num?)?.toDouble()` safely handles backends that serialize whole numbers like `5` instead of `5.0`.

### 15. `shared_preferences` vs `flutter_secure_storage`
`shared_preferences` stores unencrypted key-value pairs in plain XML or plist files for lightweight settings, while `flutter_secure_storage` encrypts sensitive secrets using Android Keystore and iOS Keychain. In `Users App`, `SettingsModel` stores `darkMode` and `cityFilter` in `SharedPreferencesAsync`, while `AuthModel` stores only `authToken` in `FlutterSecureStorage`. Storing session tokens in `shared_preferences` exposes them in plain text on rooted devices or unencrypted device backups.

### 16. Local JSON File Caching (`path_provider`)
File caching serializes API payloads to the app's local directory via `path_provider` so data survives app restarts and offline launches. In `UsersCache` (`lib/features/users/data/users_cache.dart`), we write the raw JSON list to `users.json` in `getApplicationDocumentsDirectory()`, and `HttpUserRepository.getAll()` falls back to it when `OfflineException` occurs. Reading and decoding large JSON files synchronously on the main isolate can drop frames, so keeping cache payloads compact or parsing via `compute()` protects 60fps scrolling.

### 17. `mounted` Check After `await` *
The `mounted` getter on `State` indicates whether the widget is currently active in the widget tree and safe to interact with via `context` or `setState`. In `LoginScreen` (`lib/features/auth/login_screen.dart`), after `await authModel.login(...)` completes, we check `if (!mounted) return;` before calling `Navigator.of(context)` or showing a `SnackBar`. In `UsersModel`, we avoid `mounted` completely because `ChangeNotifier` holds pure Dart state and never stores a `BuildContext`.

### 18. Keys and `ListView.builder` Performance
`ListView.builder` lazily builds only the items visible inside the viewport, while `Key`s preserve widget state and identity when list items are reordered, inserted, or removed. In `UserList` (`lib/features/users/widgets/user_list.dart`), we use `ListView.builder` with `AlwaysScrollableScrollPhysics()` so `RefreshIndicator` still works even when filtered results fit on one screen. Adding a `ValueKey(user.id)` to list rows prevents Flutter from mismatching element state if the list order changes dynamically.

### 19. Unit Tests vs Widget Tests (`MockClient` & `testWidgets`)
Unit tests verify pure Dart logic like models and repositories in isolation, while widget tests (`testWidgets`) pump widgets into a headless test environment to verify UI rendering and user taps. In `test/`, we use `MockClient` to test `HttpUserRepository` offline fallback and error mapping, and `testWidgets` with `FakeUserRepository` to verify that `UsersScreen` renders `OfflineView` and `UserList`. Widget tests execute synchronously in virtual time using `tester.pump()` and `tester.pumpAndSettle()`, making them orders of magnitude faster than integration tests on an emulator.

### 20. Android Release Build (`--dart-define`, R8, Keystore Signing)
A release build compiles Dart ahead-of-time (AOT) into native ARM machine code, strips debug assertions, and signs the binary with a private upload keystore. For `v1.0.1`, we configured `key.properties` (excluded via `.gitignore`), enabled R8 code shrinking in `build.gradle.kts`, and passed configuration via `--dart-define-from-file=env/prod.json`. Unlike `.env` assets bundled inside the APK, `--dart-define` values are compiled into constants without leaving readable plain-text config files inside the archive.

---

## Three Interview Stories

### Story 1: A Bug in Five Beats (The `TypeError` That Looked Like a Network Failure)
- **Symptom:** After switching our user endpoint to a live staging feed, the app stopped showing users and displayed a generic error screen on launch even though Postman returned HTTP 200 OK.
- **Wrong first guess:** I initially suspected `ApiClient` was timing out or failing on headers because the `Accept` header or HTTPS certificate might have been rejected on Android.
- **What actually found it:** Reading the stack trace down to the first frame in our own package (`HttpUserRepository._parse`) showed a `TypeError: type 'int' is not a subtype of type 'String'` on one user's `id` field, which was being swallowed and misclassified as a generic failure.
- **The fix:** I updated `User.fromJson` to handle numeric/string conversion safely and added an explicit `catch on TypeError` in `HttpUserRepository` that maps malformed payloads to `BadResponseException` with a clear UI message.
- **The habit:** Whenever an API call fails, I inspect the raw HTTP status code and the first project frame in the stack trace before touching network configuration.

### Story 2: A Design Decision (Repository Interface + `http.Client` Injection)
- **Decision:** We placed `UserRepository` behind an abstract interface (`HttpUserRepository` and `FakeUserRepository`) and injected `http.Client` into `ApiClient` through the constructor.
- **Alternative:** The simpler alternative was calling `http.get(...)` directly inside `UsersModel` or inside `UsersScreen.initState()` using a static helper class.
- **What the alternative would have cost:** Calling `http.get` directly in the model would have made offline demo mode (`USE_FAKES=true`) impossible without messy `if/else` flags everywhere, and unit tests would have required real internet access or fragile global overrides instead of a 20-line `MockClient`.

### Story 3: One Thing I Would Do Differently in Lab 2
- **What I would change:** I would build `FakeUserRepository` and all four UI states (loading, empty, offline error, and cached banner) on day one before integrating the real HTTP client.
- **Why:** In Lab 2, we wired the real network calls first, which meant error widgets and offline cache banners were added late and tested by manually toggling airplane mode on the phone. Building against a controllable fake repository from the start lets you verify every edge case in seconds and keeps UI widgets completely decoupled from backend quirks.
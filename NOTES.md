# Practice 15: Interview Day — Notes

## Level 1: Ninety Seconds on GitHub

### 1. Ninety Seconds on My GitHub Profile (Incognito Check)
- **What I saw:** Name (`Altynai Rgalbekova`), bio (`Flutter developer · KBTU · 2026`), pinned repository `flutter-2026` with portfolio README, two app screenshots (`list.png`, `offline.png`), five-line architecture summary, and Release `v1.0.1` with attached arm64 APK.
- **What was missing / improved:** Initially the root `README.md` was the default Flutter starter template and the repository lacked description and topics (`flutter`, `dart`, `provider`), which hid the actual `week_12` app from a quick 90-second scan.
- **Contribution graph conclusion:** Commits are concentrated around lab submission dates rather than daily steady pushes; a reviewer would conclude the code was mostly uploaded in batch milestones, so for this practice I am committing each level incrementally as I complete it.

### 2. Ninety Seconds on a Classmate's Profile
- **Classmate:** @OishyAyaulym (`github.com/OishyAyaulym/flutter_pr`)
- **Three-sentence review & first question:** From a 90-second incognito scan of her profile and pinned `flutter_pr` repository, the Flutter project structure (`lib/`, `test/`, `pubspec.yaml`) is clean and easy to navigate, though adding UI screenshots and a GitHub Release with an APK right in the README would make it faster for a recruiter to evaluate without opening the code. The commit history shows steady progression across practice tasks, making it clear how the app evolved over the semester. My first question to her would be: "How does your repository layer separate network errors from local caching or fake data when the device goes offline, and which file handles that fallback?"

---

## Level 2: CV Review ("What would you ask me first?")

### 1. Reviewer from IT / Hiring (Backend & Mobile Tech Lead)
> **Question:** "I see you listed both Flutter/Provider and a whole Java Spring Boot microservices stack with Kubernetes, RabbitMQ, and Redis in one resume—plus five different projects across two pages. If we open your `Users App` repository right now, how did you structure the offline JSON fallback in the repository layer so the UI knows whether it's showing cached or live data, and why are you targeting both mobile and backend roles simultaneously?"
>
> **Takeaway for CV:** Two pages is too long for an internship/junior CV (Level 2 requires strictly one page), and listing heavy enterprise tools like Kubernetes alongside mobile skills invites deep architectural cross-examination. Trimmed the older academic projects (`Online Doctor Appointment System`, `NoRetake`) and split skills into Core vs. Learning in `docs/cv.pdf`.

### 2. Reviewer outside IT (Friend / Non-technical)
> **Question:** "You have a lot of technical buzzwords and four big projects listed here, so it's hard for me to tell right away what you actually want to do every day—are you looking for a job making mobile apps for phones or working on bank servers? Also, why are all your projects labeled 'Personal' or 'Academic' without dates on them?"
>
> **Takeaway for CV:** Even for a non-technical reader, the positioning feels split between two different roles, and missing project dates make the timeline unclear. Replaced long bullet lists with concise 4-line project descriptions ending with direct links.

---

## Level 3: Timed Pair Practice & Voice Recording Notes

### Pair Practice Results (10 random questions, 40-second limit)
- **Completed under 40s:** 7 / 10 questions
- **Starred in `INTERVIEW.md` (`*` — took >40s or started with "it depends"):**
  - **Q4 (`ChangeNotifier` vs `ValueNotifier`):** Took 48 seconds because I spent too long explaining how `UsersModel` holds multiple state fields (`users`, `isLoading`, `error`, `fromCache`) before giving the short definition.
  - **Q10 (`context.watch` vs `context.read` vs `context.select`):** Started with *"It depends on whether you are inside `build` or an event callback..."* instead of starting directly with a crisp one-sentence definition.
  - **Q17 (`mounted` check after `await`):** Took 43 seconds; I hesitated while recalling the exact place in `UsersScreen` where we trigger `unawaited(users.load())` versus awaiting async calls in `LoginScreen`.

### Self-Recording Check (5 questions recorded on phone)
After listening back to a 5-question voice recording (`Q3`, `Q7`, `Q10`, `Q14`, `Q18`), here are the two concrete things I need to fix:
1. **Turning the third sentence into a mini-lecture:** On Q14 (JSON `int` vs `double` parsing), my first two sentences were clean (definition + `User.fromJson` mapping), but on the third sentence I kept adding extra edge cases about `num` casting and backend serialization, pushing the answer past 45 seconds. Need to stop strictly after one concrete non-tutorial fact (`BadResponseException` mapping when `TypeError` is thrown).
2. **Filler words and thinking pauses before naming files:** I noticed frequent *"so basically..."* and 2–3 second pauses right before naming the exact file in my codebase (`users_cache.dart` vs `http_user_repository.dart`). Need to drill the file names alongside the definitions so the second sentence comes out automatically.

---

## Level 4: Live-Coding Warm-ups (20-minute timer)

### Warm-up 1: Counter App + `ChangeNotifier` + Second Screen
- **How far I got in 20 minutes:** Completed full task in 16 minutes—created `CounterModel extends ChangeNotifier`, wrapped `MaterialApp` in `ChangeNotifierProvider`, added a second screen (`SecondScreen`) reading `context.watch<CounterModel>().count`, and wired increment/decrement buttons on both screens using `context.read<CounterModel>()`.
- **Where I stalled:** Spent ~2 minutes fixing an import path and double-checking that `Provider` was placed above `MaterialApp` so `Navigator.push` routes could access the same `CounterModel` instance.
- **What I would say at minute 18:** *"Both screens now share the same `CounterModel` cleanly via `Provider` above `MaterialApp`, and the app runs without rebuild loops—I can add a unit test for `CounterModel` next if you'd like."*

### Warm-up 2 (Attempt 1): Fake Repository + 4-Branch Switch (`mounted`-free Model)
- **Time taken:** 19 minutes 30 seconds (committed at the 20-minute mark).
- **How far I got:** Implemented `FakeItemsRepository` with a `shouldFail` toggle, `ItemsModel` taking the repository via constructor (no `BuildContext` or `mounted` checks), and a 4-branch `switch` rendering loading spinner, error view with Retry button, empty state, and `ListView.builder`.
- **Where I stalled:** Spent ~4 minutes deciding on a clean sealed state representation for the 4 branches so the `switch` statement stayed exhaustive without nested ternary operators.
- **What I would say at minute 18:** *"I have all four states wired up in the `switch` and tested the retry flow against the failing fake repository; next I would extract the error widget into its own `const` class and add a widget test for the retry tap."*

### Warm-up 2 (Attempt 2 — two days later, without looking at Attempt 1)
- **Time taken:** 13 minutes 10 seconds.
- **Difference between attempts:** **6 minutes 20 seconds faster** (~6 min).
- **Reflection:** The plan came out smoothly in the first 90 seconds without hesitation—I immediately wrote the `ItemsState` sealed hierarchy and `FakeItemsRepository` first, then connected the `ChangeNotifier` and `switch` UI cleanly with time left to verify every branch on screen.

### Warm-up 3: Two-Field Form + Validators + Unit Test
- **Time taken:** 20 minutes (committed at the buzzer).
- **How far I got:** Built a `StatefulWidget` form with `GlobalKey<FormState>`, created and disposed `emailController` and `passwordController` properly in `State`, extracted `validateEmail` and `validatePassword` as top-level pure functions in `lib/validators.dart`, and wrote unit tests in `test/validators_test.dart` covering valid and invalid inputs.
- **Where I stalled:** Spent ~3 minutes running `flutter test` after a typo in the test import path, leaving no extra time to style the error banner, though all functional requirements and the unit tests passed.
- **What I would say at minute 18:** *"Both controllers are properly disposed, form validation triggers on submit via `GlobalKey<FormState>`, and the pure validator functions are covered by passing unit tests—want me to add a widget test for form submission next?"*
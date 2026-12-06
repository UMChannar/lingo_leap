<div align="center">

<img src="assets/images/app_icon.png" width="96" alt="Lingo Leap app icon">

# Lingo Leap

**A local-first, gamified Spanish learning app with bite-sized lessons, speech practice, spaced repetition, streaks, hearts and weekly leagues.**

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platform-iOS%20%7C%20Android-58A700)
![Tests](https://img.shields.io/badge/tests-336%20passing-58A700)

</div>

## Download

Android only: get the latest APK from the [Releases page](https://github.com/UMChannar/lingo_leap/releases/latest).

1. On your phone, download `lingo-leap-<version>.apk` from the latest release.
2. Open the file. Android will ask you to allow installing from unknown sources for your browser or file manager; allow it.
3. Updates install over the old version and keep your progress.

## Screenshots

| Learning path | Lesson engine | Practice | Leagues | Profile |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/path.png" width="180"> | <img src="docs/screenshots/lesson.png" width="180"> | <img src="docs/screenshots/practice.png" width="180"> | <img src="docs/screenshots/leagues.png" width="180"> | <img src="docs/screenshots/profile.png" width="180"> |

## Features

**Learning path & guidebooks**
- Structured **English → Spanish** course across 3 units (15 lessons + 3 unit checkpoints, 180 exercises) seeded from versioned JSON.
- Winding vertical path with locked, active and completed node states, plus per-unit colour palettes.
- Unit guidebooks with key phrases (tap to hear via TTS) and formatted grammar tips.

**Interactive lesson engine (8 exercise types)**
- **Multiple choice (image)**, **Translate (word bank)**, **Translate (typing)** with Spanish accent chips and lenient matching (case, accents, punctuation, Levenshtein ≤ 1), **Match pairs**, **Fill in the blank**, **Listen & tap** (normal + slow TTS), **Listen & type**, and **Speak** (on-device STT with similarity scoring and 1-hour skip).
- Wrong answers re-queue at the end of the session until mastered.
- Sound effects (`audioplayers`), haptics, green/red feedback sheets and a bouncing mascot celebration on completion.

**Gamification & daily goals**
- XP per exercise plus completion, perfect-lesson and combo bonuses.
- Daily XP goal ring with goal-met celebration and 7-day streak calendar.
- Streak tracking per local day with gem-purchasable streak freezes.
- 5-heart system: lose 1 per mistake, regenerate 1 every 4 hours (live countdown), refill with gems or earn hearts back in Practice.

**Practice, spaced repetition & vocabulary**
- Simplified **SM-2 spaced repetition** scheduler tracking ease, interval, repetitions and strength per word.
- Due/weak-word practice sessions with TTS audio that award +1 heart on completion.
- Mistakes review to replay and clear recently missed exercises.
- Searchable vocabulary list with colour-coded strength bars and tap-to-hear pronunciation.

**Weekly leagues & profile stats**
- Weekly leaderboard (Bronze → Diamond) with 20 deterministic demo bots, Top 7 promotion zone and Bottom 5 demotion zone.
- Profile statistics, 7-day XP bar chart (`fl_chart`) and a 6-milestone achievements grid.

**Settings, notifications & everywhere**
- Configurable daily goal, local daily & evening streak-at-risk reminders (`flutter_local_notifications`), sound effects, speaking/listening exercise toggles and local progress reset.
- Light, dark and system themes with Fredoka & Nunito typography.

## Privacy

Everything stays on your device in a local SQLite database and `SharedPreferences`. There are no accounts, no cloud tracking and no analytics in this MVP.

## Tech stack and architecture

- Flutter (Dart 3 sealed classes, records, pattern matching) with **Clean Architecture** (feature-first) and **no codegen**.
- `flutter_bloc` + `bloc_concurrency` for state management, `get_it` for DI, `go_router` for shell navigation.
- `sqflite` with versioned step-by-step migrations (`v1`–`v4`) and reactive table streams (`DbChangeNotifier`).
- `flutter_tts`, `speech_to_text`, `audioplayers`, `fl_chart`, `flutter_local_notifications` and `diacritic`.
- Pure Dart domain services (`AnswerChecker`, `LessonQueue`, `XpCalculator`, `HeartsCalculator`, `StreakService`, `Sm2Scheduler`, `LeagueRules`, `AchievementEvaluator`) backed by 336 unit, datasource, bloc and widget tests.

```
lib/
  app.dart           MaterialApp.router, live ThemeCubit, localization
  bootstrap.dart     DB open, DI, notifications, content & demo seeding
  l10n/              ARB localization strings
  core/
    database/        sqflite open, migrations (v1-v4), DbChangeNotifier, DemoDataSeeder
    di/              get_it registration
    error/           Result<T>, Failures, Exceptions, guard helpers
    router/          go_router shell & routes
    services/        TTS, STT, SoundEffectsService, LocalNotificationService
    storage/         PreferencesService, SecureStorageService
    theme/           design tokens, light/dark themes, Game/Course/Lesson color extensions
    widgets/         3D AppPressable, AppButton, HopMascot, nav bar, states
  features/
    onboarding/      5-step onboarding flow & preferences
    course/          JSON seeder, learning path & guidebooks
    lesson/          pluggable exercise engine & all 8 exercise views
    progress/        XP, hearts regen, streaks, gems & top-bar stat sheets
    practice/        SM-2 spaced repetition, mistakes review & vocabulary
    leagues/         weekly standings, LeagueRules & bot seeder
    profile/         7-day XP chart & achievements grid
    settings/        daily goal, reminders, audio/exercise toggles & theme
```

## Getting started

Prerequisite: the [Flutter](https://docs.flutter.dev/get-started/install) stable SDK.

```sh
flutter pub get
flutter gen-l10n
flutter run
```

> On a fresh install, `DemoDataSeeder` pre-seeds Unit 1 completed, a 7-day streak & XP chart, 22 learned words and a Top 6 league position so every tab is immediately demoable. Use **Profile → Settings → Reset progress** to start from scratch.

Checks:

```sh
flutter test
flutter analyze
```

## Releasing

Optional one-time release signing setup (without these secrets, CI builds with debug signing):

1. Create an upload keystore outside the repo (alias `upload`) and back it up somewhere safe.
2. For local signed builds, create the gitignored `android/key.properties` (`storeFile` must be an absolute path):

   ```
   storeFile=/absolute/path/to/lingo-leap-upload.jks
   storePassword=<store password>
   keyAlias=upload
   keyPassword=<key password>
   ```

3. Add these repository secrets for CI: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

Each release:

1. Bump `version:` in `pubspec.yaml` (raise the `+N` build number every time) and commit.
2. Tag and push: `git tag vX.Y.Z`, then `git push origin main vX.Y.Z`. The tag must equal the `pubspec.yaml` version without `+N`.
3. The GitHub Actions workflow verifies analysis + tests and publishes `lingo-leap-X.Y.Z.apk` as a GitHub Release.

## Roadmap

- Placement test for non-beginners
- Additional language courses (French, German, Japanese)
- Optional account sign-up and cloud sync
- Friends weekly leaderboard

## License

MIT

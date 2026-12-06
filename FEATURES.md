# Lingo Leap
> Gamified language learning (Duolingo-style): bite-sized lessons, XP, streaks, hearts, leagues.

## MVP Scope
- 1 course fully built: **English → Spanish** (structure supports more)
- Content: 3 units × 5 lessons, seeded from JSON (Firestore or bundled assets)
- Audio via device TTS (no recorded audio needed)
- Platforms: Android + iOS

---

## 1. Onboarding
- [x] Language picker ("I want to learn…") with flags
- [x] Reason: Travel, Career, School, Fun
- [ ] Level: Beginner → take placement test **or** start from scratch
- [x] Daily goal: Casual 5 min / Regular 10 / Serious 15 / Intense 20 (XP target)
- [ ] Reminder time + notification permission
- [ ] Sign up later (guest mode first, prompt after first lesson to save progress)

## 2. Learning Path (Home)
- [x] Vertical winding path of lesson nodes per unit
- [x] Node states: locked / current (bouncing) / completed (crown/stars)
- [x] Unit header: title, description, color theme, guidebook (key phrases & grammar tips)
- [x] Unit checkpoint test at the end of each unit (unlocks next)
- [x] Top bar: streak 🔥, XP/gems 💎, hearts ❤️, language flag

## 3. Lesson Engine
- [x] Lesson = 10–15 exercises, mixed types
- [x] Progress bar at top, close (with "are you sure?" sheet)
- [x] Check button → feedback sheet: green (correct) / red (correct answer shown)
- [x] Wrong answers re-queued at end of lesson
- [x] Sound effects for correct / wrong; haptics
- [x] Lesson complete screen: XP earned, accuracy %, time taken, combo bonus
- [x] Animated celebration (Lottie / Rive mascot)

### Exercise Types
- [x] **Multiple choice (image)**: "Which one is 'the apple'?", 3–4 picture cards
- [x] **Translate (word bank)**: tap word tiles to build a sentence; tiles animate into answer row
- [x] **Translate (typing)**: free text, lenient matching (case, punctuation, accents, typo tolerance via Levenshtein ≤1)
- [x] **Match pairs**: tap pairs of words (target ↔ native), 5 pairs
- [x] **Listen & tap**: TTS plays sentence (normal + slow 🐢), build with tiles
- [x] **Listen & type**: type what you hear
- [x] **Fill in the blank**: choose missing word
- [x] **Speak**: say the sentence; speech-to-text compared to target (similarity threshold), "Can't speak now" skip

## 4. Gamification
- [x] **XP**: per exercise + lesson completion bonus + perfect lesson bonus
- [x] **Daily goal** ring; goal-met celebration
- [x] **Streak**: +1 for each day goal met; streak calendar; streak freeze (buy with gems)
- [x] **Hearts**: 5 max, lose 1 per mistake, regen 1 per 4h; 0 hearts → practice to earn back or wait
- [x] **Gems**: earned from lessons/achievements; spend on streak freeze, heart refill
- [x] **Leagues**: weekly leaderboard (Bronze → Silver → Gold…), groups of ~30, top 7 promote, bottom 5 demote (Cloud Function or mock bots for demo)
- [x] **Achievements**: First lesson, 7-day streak, 1000 XP, Perfect 10 lessons, Night owl, etc.
- [x] Combo counter for consecutive correct answers

## 5. Practice & Review
- [x] **Spaced repetition** of learned words (simplified SM-2: interval + ease per word)
- [x] "Practice" button: builds a session from due/weak words
- [x] Mistakes review: redo exercises answered wrong recently
- [x] Vocabulary list: all learned words with strength bars, tap to hear (TTS)

## 6. Profile & Social
- [x] Profile: avatar, name, joined date, total XP, streak, league, courses
- [x] Stats: XP per day chart (last 7 days), lessons completed, words learned
- [x] Achievements grid
- [ ] Friends: follow by username, friends' XP in a weekly list (stretch)

## 7. Notifications
- [x] Daily reminder at chosen time
- [x] Streak-at-risk reminder (evening if goal not met)
- [ ] Hearts refilled
- [ ] League ending soon / promoted (push via FCM)

## 8. Settings
- [x] Daily goal, reminder time, sound effects on/off, speaking exercises on/off, listening on/off
- [x] Theme light/dark
- [ ] Account: email, password, logout, delete account

---

## Content Model (JSON → Firestore / assets)
```
course { id, from, to, units[] }
unit   { id, title, color, guidebook, lessons[] }
lesson { id, title, exercises[] }
exercise {
  type: mcq_image | word_bank | type_translate | match_pairs |
        listen_tap | listen_type | fill_blank | speak,
  prompt, answer, acceptedAnswers[], options[], tiles[], pairs[], imageUrl
}
```

## User Data (Firestore)
- `users/{uid}`: profile, dailyGoalXp, streak{current, longest, lastActiveDate, freezes}, hearts{count, lastRegenAt}, gems, totalXp, leagueId
- `users/{uid}/progress/{courseId}`: completedLessons[], currentUnit, currentLesson
- `users/{uid}/words/{wordId}`: strength, ease, intervalDays, dueAt
- `users/{uid}/xpLog/{date}`: xp
- `leagues/{leagueId}`: tier, weekStart, members[{uid, name, avatar, weeklyXp}]

## Tech / Packages
- `flutter_bloc`, `bloc_concurrency`, `get_it`, `go_router` + core stack in `CLAUDE.md`
- `firebase_auth`, `cloud_firestore`, `firebase_messaging`
- `flutter_tts`, `speech_to_text`
- `rive` / `lottie` (mascot & celebrations), `audioplayers` (SFX)
- `fl_chart`, `flutter_local_notifications`, `shared_preferences`

## Showcase Highlights
- Pluggable exercise engine (one widget per exercise type, driven by JSON)
- Rich micro-interactions: tile animations, feedback sheets, celebrations
- Gamification systems: streaks, hearts regen timer, leagues
- TTS + speech recognition
- Spaced-repetition algorithm

## Out of Scope (MVP)
- Subscriptions (Super), stories/podcasts, AI chat, user-generated courses, admin CMS

## Demo Script (~60s)
1. Onboarding → pick Spanish, daily goal
2. Path screen → start lesson
3. Show 4–5 exercise types incl. word bank, listen, speak
4. Wrong answer → heart lost → lesson complete celebration
5. Streak + league leaderboard + profile stats

---

## Notes
- **Firebase removed by product decision.** The MVP is local-only (SQLite + SharedPreferences); the CLAUDE.md Firebase sections do not apply. No `firebase_*` packages, no Firebase init, no `firebase_options.dart`. Auth/sync scope for M8 is to be decided.
- **Onboarding (M1):** 5 steps (language, reason, level, daily goal, reminder), shown as "Step N of 5" at 20/40/60/80/100%. The mockup's "of 6" was wrong.
- **Level step:** "Find my level" (placement test) is shown disabled with a COMING SOON tag; "Start from scratch" is the only selectable option. `StartLevel.placement` exists in domain for later. The Level checkbox stays unticked.
- **Reminder:** only the time and the on/off choice are stored. Notification permission and scheduling are not built yet, so "Reminder time + notification permission" stays unticked.
- **Daily goal XP:** Casual 5 min = 10 XP, Regular 10 = 20, Serious 15 = 30, Intense 20 = 40 (2 XP/min). The goal is stored by name; XP is derived in domain code so numbers can change without a migration.
- **Storage:** answers live in one `user_stats` row (migration v1, onboarding columns only; M2 added the content tables and `lesson_progress` in v2; M5 adds XP/streak/hearts in v3). The `onboarding_seen` flag lives in SharedPreferences and is written only after the SQLite write succeeds. Because nothing syncs, `user_stats` has no `is_deleted` / `sync_status` columns.
- **Guest mode:** setup finished with no account. "I already have an account" on Welcome shows a "coming soon" snackbar placeholder. The guest "save your progress" prompt after the first lesson is still pending (M3).
- **`OnboardingStatusCubit`** is an app-scoped lazy singleton (not a factory like other cubits) because both the router redirect and the pages share it.
- **Killing the app mid-onboarding** discards the answers; the next launch starts at Welcome.
- **Deferred core files/packages:** `firestore_paths`, `connectivity_service`, `notification_service`, TTS/STT services, `validators`, `env.dart`; packages `cryptography`, `connectivity_plus`, `flutter_local_notifications` and the section 20 extras arrive with the milestone that needs them.
- **Fonts:** Fredoka and Nunito static TTFs are bundled in `assets/fonts/` (SIL OFL, license texts registered with `LicenseRegistry`).
- **Course content (M2):** `assets/content/es_en/course.json` holds 3 units (Greetings & basics, Food & drink, Travel & places), each with 5 lessons and a checkpoint, 10 exercises each (180 total). `ContentSeeder` is the `SeedCourseContent` use case, run in `bootstrap()` before the first screen. It imports only when the bundled `contentVersion` is higher than the stored one (`content_meta` table), so **bump `contentVersion` whenever `course.json` changes** (currently 2). A failed import is logged and never crashes the app; the path shows an error with "Try again".
- **Course id** is `<target>_<source>`: `es_en` means you learn Spanish (es) from English (en). `course.json` states it with `"from": "en", "to": "es"`.
- **Content ids** are stable readable strings (`es_en.u1.l3`, `es_en.u1.cp`), not UUIDs, because they are bundled content rather than user records and progress must survive re-seeding.
- **`lesson_progress` has no foreign key to `lessons` on purpose.** Re-seeding deletes and reinserts lessons; a cascade would wipe progress. Progress rows for lessons that no longer exist are ignored.
- **Migration v2** (M2) adds `units`, `lessons`, `exercises`, `content_meta` and `lesson_progress`. M5's XP/streak/hearts columns therefore go in v3.
- **Reactive reads:** `DbChangeNotifier`, `StreamUseCase`, `guardStream` and the `bloc_concurrency` package were added in M2 (`PathBloc` uses `restartable()`).
- **Exercise mix:** every lesson contains all 8 exercise types across the unit. M3 skips types that have no widget yet (listen, speak, type) until M4.
- **Top bar:** the Learn tab shows starting values (streak 0, gems 0, hearts 5) until M5 supplies real data, so "Top bar" stays unticked. The checkpoint test is played in M3, so that item stays unticked too.
- **Unit description** is shown as a subtitle on the Guidebook page, not on the path card.
- **Guidebook speaker buttons** are hidden until M4 adds text-to-speech.
- **Picture exercises:** `mcq_image` options store an `imageKey` from a fixed list of 17 words (`PictureKey`). M3 renders each as a Material icon on a tinted card.
- **Derived colours (M2)** that the mockups do not define: unit 3 teal label/halo `#DDF6F3`, guidebook button `#0F968A` (border `#4CC9BC`), START text `#0D8379`, dark halo `#123330`, dark START text `#5FD9CC`; unit 1 dark halo `#1F2E14`, START text `#9BE04A`; unit 2 light halo `#EDE9FF`, START text `#5A43D6`; dark guidebook tip card background `#2E2713`, title `#FFC22E`, text `#E8DDBA`, mini cards `#121812`.
- **Typography:** the path uses the nearest existing text styles (unit title 24 instead of 22, stat numbers 18 instead of 17, "Key phrases" 20 instead of 19, START bubble 17 instead of 16).
- **Lesson engine (M3):** replaces `LessonPlaceholderPage` with `LessonPage` (`LessonBloc`, `LessonQueue`, `AnswerChecker` with `diacritic` + Levenshtein ≤ 1 for answers of length ≥ 3, and `ExerciseWidgetRegistry`). `LoadLesson` filters to `mcq_image`, `word_bank`, and `match_pairs` (4 exercises per lesson/checkpoint in `course.json`) until M4 adds the remaining 5 exercise widgets.
- **Lesson progress & checkpoints (M3):** opening a lesson records `started_at` (activating the path's "JUMP BACK IN" state); completing a lesson or checkpoint updates `lesson_progress` and notifies `DbChangeNotifier`, immediately unlocking the next node or unit.
- **Lesson completion & hearts (M3):** `LessonCompleteView` displays accuracy %, time taken, and exercise count, plus a guest "Save your progress" card after the learner's first completed lesson (tapping "Create account" shows the coming-soon snackbar until M8). XP earned, combo bonus, persistent hearts/regen, and SFX stay unticked until M5/M9; haptics are wired in M3.
- **Speech & remaining exercises (M4):** added `flutter_tts` (`TextToSpeechService`) and `speech_to_text` (`SpeechRecognitionService`) with Android/iOS mic & speech permissions. Enabled all 8 exercise types (10 mixed exercises per lesson): `TypeTranslateExerciseView`, `FillBlankExerciseView`, `ListenTapExerciseView`, `ListenTypeExerciseView`, and `SpeakExerciseView`, plus Guidebook key-phrase speaker buttons.
- **Speaking similarity & skip (M4):** `AnswerChecker.checkSpeech` compares normalized transcripts with a 0.75 similarity threshold. Tapping "Can't speak now" stores `speak_disabled_until` (+1h in `PreferencesService`), skips remaining `SpeakExercise` items in the current queue without losing hearts, and filters them in `LoadLesson` until the hour elapses.
- **Gamification & progress (M5):** Migration v3 adds XP/gems/hearts/streak columns to `user_stats` and creates `xp_log` (daily local-date XP totals). `XpCalculator` (2 XP/exercise + 10/20 completion + 5 perfect + 2/5 combo bonus, 5/15 base gems + 5 perfect gems), `HeartsCalculator` (max 5, -1 per mistake, +1 per 4h, 50-gem refill), and `StreakService` (local-day streak, 30-gem freeze up to 2 held) power `ProgressCubit` (1s regen ticker) and interactive top-bar sheets (`StreakSheet` with `DailyGoalRing` + 7-day calendar, `GemsSheet`, `HeartsSheet`). `LessonBloc` persists heart loss via `ConsumeHeart` and awards XP/gems/streak via `RecordLessonReward`, displayed on `LessonCompleteView`. Practice-to-earn-hearts connects in M6.
- **Practice & review (M6):** Migration v4 adds `words` (SM-2 strength, ease, interval_days, repetitions, due_at) and `mistakes` tables. `LessonBloc` records missed exercises via `RecordMistake` and extracts vocabulary from completed lessons via `LessonWordExtractor` + `RecordLearnedWords`. `Sm2Scheduler` drives `PracticeSessionPage` (due/weak word recall with TTS and +1 heart earned via `EarnPracticeHeart`), `MistakesReviewPage` replays and clears missed exercises, and `VocabularyPage` shows searchable learned words with color-coded strength bars and tap-to-hear TTS.
- **Leagues, achievements & profile (M7):** Added `fl_chart` for the 7-day XP bar chart. `LeagueRules` (top 7 promote, bottom 5 demote, Bronze → Diamond) + deterministic `LeagueBotSeeder` (20 bots per week) power `LeaguesPage` from local weekly `xp_log`. `AchievementEvaluator` computes 6 milestones (First Steps, Wildfire 7-day streak, XP Champion 1000 XP, Steady Learner 5 lessons, Word Collector 20 words, Unit Master checkpoint) displayed in `AchievementsGrid` on `ProfilePage`. Friends remain unticked (stretch, local-only MVP).
- **Settings & local notifications (M8):** Added `flutter_local_notifications`, `timezone`, and `flutter_timezone` with Android `POST_NOTIFICATIONS` permission. `LocalNotificationService` requests notification permission and schedules repeating daily + 20:00 streak-at-risk reminders. `SettingsPage` (opened from Profile header) updates daily goal, reminder time, sound/speaking/listening toggles (wired into `LoadLesson` exercise filtering), live `ThemeCubit` (System/Light/Dark), and local progress reset. Cloud account auth/FCM push remain unticked per the local-only MVP decision.
- **Polish & celebrations (M9):** Added `audioplayers` + bundled WAV chimes (`assets/audio/correct.wav`, `wrong.wav`, `complete.wav`) behind `SoundEffectsService` (respects `soundEffectsEnabled` preference) wired into `LessonScreen` alongside haptics. Added `CelebrationMascot` (bouncing `HopMascot` + theme-colored confetti burst painter, respecting `disableAnimations`) on `LessonCompleteView`.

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
- [ ] Vertical winding path of lesson nodes per unit
- [ ] Node states: locked / current (bouncing) / completed (crown/stars)
- [ ] Unit header: title, description, color theme, guidebook (key phrases & grammar tips)
- [ ] Unit checkpoint test at the end of each unit (unlocks next)
- [ ] Top bar: streak 🔥, XP/gems 💎, hearts ❤️, language flag

## 3. Lesson Engine
- [ ] Lesson = 10–15 exercises, mixed types
- [ ] Progress bar at top, close (with "are you sure?" sheet)
- [ ] Check button → feedback sheet: green (correct) / red (correct answer shown)
- [ ] Wrong answers re-queued at end of lesson
- [ ] Sound effects for correct / wrong; haptics
- [ ] Lesson complete screen: XP earned, accuracy %, time taken, combo bonus
- [ ] Animated celebration (Lottie / Rive mascot)

### Exercise Types
- [ ] **Multiple choice (image)**: "Which one is 'the apple'?", 3–4 picture cards
- [ ] **Translate (word bank)**: tap word tiles to build a sentence; tiles animate into answer row
- [ ] **Translate (typing)**: free text, lenient matching (case, punctuation, accents, typo tolerance via Levenshtein ≤1)
- [ ] **Match pairs**: tap pairs of words (target ↔ native), 5 pairs
- [ ] **Listen & tap**: TTS plays sentence (normal + slow 🐢), build with tiles
- [ ] **Listen & type**: type what you hear
- [ ] **Fill in the blank**: choose missing word
- [ ] **Speak**: say the sentence; speech-to-text compared to target (similarity threshold), "Can't speak now" skip

## 4. Gamification
- [ ] **XP**: per exercise + lesson completion bonus + perfect lesson bonus
- [ ] **Daily goal** ring; goal-met celebration
- [ ] **Streak**: +1 for each day goal met; streak calendar; streak freeze (buy with gems)
- [ ] **Hearts**: 5 max, lose 1 per mistake, regen 1 per 4h; 0 hearts → practice to earn back or wait
- [ ] **Gems**: earned from lessons/achievements; spend on streak freeze, heart refill
- [ ] **Leagues**: weekly leaderboard (Bronze → Silver → Gold…), groups of ~30, top 7 promote, bottom 5 demote (Cloud Function or mock bots for demo)
- [ ] **Achievements**: First lesson, 7-day streak, 1000 XP, Perfect 10 lessons, Night owl, etc.
- [ ] Combo counter for consecutive correct answers

## 5. Practice & Review
- [ ] **Spaced repetition** of learned words (simplified SM-2: interval + ease per word)
- [ ] "Practice" button: builds a session from due/weak words
- [ ] Mistakes review: redo exercises answered wrong recently
- [ ] Vocabulary list: all learned words with strength bars, tap to hear (TTS)

## 6. Profile & Social
- [ ] Profile: avatar, name, joined date, total XP, streak, league, courses
- [ ] Stats: XP per day chart (last 7 days), lessons completed, words learned
- [ ] Achievements grid
- [ ] Friends: follow by username, friends' XP in a weekly list (stretch)

## 7. Notifications
- [ ] Daily reminder at chosen time
- [ ] Streak-at-risk reminder (evening if goal not met)
- [ ] Hearts refilled
- [ ] League ending soon / promoted (push via FCM)

## 8. Settings
- [ ] Daily goal, reminder time, sound effects on/off, speaking exercises on/off, listening on/off
- [ ] Theme light/dark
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
- **Storage:** answers live in one `user_stats` row (migration v1, onboarding columns only; M5 adds XP/streak/hearts in v2). The `onboarding_seen` flag lives in SharedPreferences and is written only after the SQLite write succeeds. Because nothing syncs, `user_stats` has no `is_deleted` / `sync_status` columns.
- **Guest mode:** setup finished with no account. "I already have an account" on Welcome shows a "coming soon" snackbar placeholder. The guest "save your progress" prompt after the first lesson is still pending (M3).
- **`OnboardingStatusCubit`** is an app-scoped lazy singleton (not a factory like other cubits) because both the router redirect and the pages share it.
- **Killing the app mid-onboarding** discards the answers; the next launch starts at Welcome.
- **Deferred core files/packages:** `firestore_paths`, `db_change_notifier`, `connectivity_service`, `notification_service`, TTS/STT services, `validators`, `env.dart`, `StreamUseCase`; packages `bloc_concurrency`, `cryptography`, `connectivity_plus`, `flutter_local_notifications` and the section 20 extras arrive with the milestone that needs them.
- **Fonts:** Fredoka and Nunito static TTFs are bundled in `assets/fonts/` (SIL OFL, license texts registered with `LicenseRegistry`).

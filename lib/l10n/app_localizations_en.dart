// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lingo Leap';

  @override
  String get mascotLabel => 'Hop, the Lingo Leap frog';

  @override
  String get welcomeChipOne => '¡Hola!';

  @override
  String get welcomeChipTwo => 'gracias';

  @override
  String get welcomeChipThree => 'el café';

  @override
  String get welcomeWordmark => 'Lingo Leap';

  @override
  String get welcomeSubtitle =>
      'Learn a language in 5 minutes a day. Free, fun and hop-by-hop.';

  @override
  String get welcomeGetStarted => 'GET STARTED';

  @override
  String get welcomeHaveAccount => 'I ALREADY HAVE AN ACCOUNT';

  @override
  String get accountComingSoon =>
      'Accounts are coming soon. Start as a guest for now.';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingBack => 'Back';

  @override
  String get continueButton => 'CONTINUE';

  @override
  String get comingSoon => 'COMING SOON';

  @override
  String get languageBubble => 'What would you like to learn?';

  @override
  String get languageForEnglishSpeakers => 'For English speakers';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageFrench => 'French';

  @override
  String get languageGerman => 'German';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languageJapanese => 'Japanese';

  @override
  String reasonBubble(String language) {
    return 'Why are you learning $language?';
  }

  @override
  String get reasonTravel => 'Travel';

  @override
  String get reasonCareer => 'Career';

  @override
  String get reasonSchool => 'School';

  @override
  String get reasonFun => 'Just for fun';

  @override
  String get levelBubble => 'Now let’s find the best place to start!';

  @override
  String get levelScratchTitle => 'Start from scratch';

  @override
  String levelScratchSubtitle(String language) {
    return 'Take the easiest lesson of the $language course';
  }

  @override
  String get levelPlacementTitle => 'Find my level';

  @override
  String get levelPlacementSubtitle =>
      'Take a short placement test and skip ahead';

  @override
  String get goalBubble => 'How much time can you give each day?';

  @override
  String goalTitle(int minutes) {
    return '$minutes min / day';
  }

  @override
  String get goalTagCasual => 'Casual';

  @override
  String get goalTagRegular => 'Regular';

  @override
  String get goalTagSerious => 'Serious';

  @override
  String get goalTagIntense => 'Intense';

  @override
  String get goalFootnote => 'You can change this anytime in Settings.';

  @override
  String get reminderTitle => 'When should Hop remind you?';

  @override
  String get reminderSubtitle =>
      'Learners with a daily reminder are far more likely to keep their streak.';

  @override
  String get reminderMorning => 'Morning';

  @override
  String get reminderLunch => 'Lunch';

  @override
  String get reminderEvening => 'Evening';

  @override
  String get reminderCustom => 'Custom';

  @override
  String get reminderPick => 'Pick';

  @override
  String get reminderPreviewLabel => 'PREVIEW';

  @override
  String reminderPreviewApp(String time) {
    return 'Lingo Leap · $time';
  }

  @override
  String reminderPreviewText(int minutes, String language) {
    return 'Hop says: $minutes minutes of $language keeps your streak alive!';
  }

  @override
  String get reminderTurnOn => 'TURN ON REMINDERS';

  @override
  String get reminderNotNow => 'NOT NOW';

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabPractice => 'Practice';

  @override
  String get tabLeagues => 'Leagues';

  @override
  String get tabProfile => 'Profile';

  @override
  String get placeholderPracticeTitle => 'Practice';

  @override
  String get placeholderPracticeMessage =>
      'Review what you have learned. Coming soon.';

  @override
  String get placeholderLeaguesTitle => 'Leagues';

  @override
  String get placeholderLeaguesMessage =>
      'Compete with other learners. Coming soon.';

  @override
  String get placeholderProfileTitle => 'Your profile';

  @override
  String get placeholderProfileMessage =>
      'Stats and achievements are coming soon.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonLoading => 'Loading';

  @override
  String pathUnitLabel(int unit) {
    return 'Unit $unit · Section 1';
  }

  @override
  String get pathOpenGuidebook => 'Open guidebook';

  @override
  String get pathStart => 'START';

  @override
  String get pathJumpBackIn => 'JUMP BACK IN';

  @override
  String pathLessonCompleted(int number) {
    return 'Lesson $number, completed';
  }

  @override
  String pathLessonStart(int number) {
    return 'Lesson $number, start';
  }

  @override
  String pathLessonContinue(int number) {
    return 'Lesson $number, continue';
  }

  @override
  String pathLessonLocked(int number) {
    return 'Lesson $number, locked';
  }

  @override
  String get pathCheckpointCompleted => 'Unit checkpoint, completed';

  @override
  String get pathCheckpointStart => 'Unit checkpoint, start';

  @override
  String get pathCheckpointContinue => 'Unit checkpoint, continue';

  @override
  String get pathCheckpointLocked => 'Unit checkpoint, locked';

  @override
  String get pathLockedLessonMessage =>
      'Complete the lessons above to unlock this one.';

  @override
  String get pathLockedCheckpointMessage =>
      'Finish every lesson in this unit to unlock the checkpoint.';

  @override
  String pathCourseChipLabel(String language) {
    return 'Course: $language';
  }

  @override
  String pathStreakLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streak $count days',
      one: 'Streak $count day',
    );
    return '$_temp0';
  }

  @override
  String pathGemsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gems',
      one: '$count gem',
    );
    return '$_temp0';
  }

  @override
  String pathHeartsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts',
      one: '$count heart',
    );
    return '$_temp0';
  }

  @override
  String get pathErrorTitle => 'We couldn\'t load your path';

  @override
  String get pathEmptyTitle => 'No lessons yet';

  @override
  String get pathEmptyMessage =>
      'Your lessons are not on this device yet. Try again to load them.';

  @override
  String get pathLoadingLabel => 'Loading your learning path';

  @override
  String guidebookUnitLabel(int unit) {
    return 'Unit $unit guidebook';
  }

  @override
  String get guidebookClose => 'Close guidebook';

  @override
  String get guidebookKeyPhrases => 'Key phrases';

  @override
  String get guidebookPlayPhrase => 'Play pronunciation';

  @override
  String get guidebookGrammarTip => 'Grammar tip';

  @override
  String get guidebookErrorTitle => 'We couldn\'t load the guidebook';

  @override
  String get lessonLoadingLabel => 'Loading lesson';

  @override
  String get lessonErrorTitle => 'We couldn\'t load this lesson';

  @override
  String get lessonEmptyTitle => 'No exercises available';

  @override
  String get lessonEmptyMessage =>
      'This lesson does not have playable exercises yet.';

  @override
  String get lessonBackToPath => 'BACK TO PATH';

  @override
  String get lessonClose => 'Close lesson';

  @override
  String lessonProgressLabel(int percent) {
    return 'Lesson progress: $percent%';
  }

  @override
  String get lessonRetryBadge => 'PREVIOUS MISTAKE';

  @override
  String get lessonCheck => 'CHECK';

  @override
  String get lessonContinue => 'CONTINUE';

  @override
  String get lessonMcqInstruction => 'Select the correct image';

  @override
  String get lessonWordBankInstruction => 'Translate this sentence';

  @override
  String get lessonWordBankPlaceholder =>
      'Tap words below to build your answer';

  @override
  String get lessonMatchPairsInstruction => 'Tap the matching pairs';

  @override
  String get lessonFeedbackCorrect => 'Nicely done!';

  @override
  String lessonFeedbackCombo(int count) {
    return '$count in a row!';
  }

  @override
  String get lessonFeedbackTypo => 'Watch out for a small typo:';

  @override
  String get lessonFeedbackWrong => 'Not quite';

  @override
  String get lessonFeedbackExpectedLabel => 'Correct answer:';

  @override
  String get lessonQuitTitle => 'Wait, don’t go!';

  @override
  String get lessonQuitMessage =>
      'You’ll lose your progress in this lesson if you quit now.';

  @override
  String get lessonQuitKeepLearning => 'KEEP LEARNING';

  @override
  String get lessonQuitEndSession => 'END SESSION';

  @override
  String get lessonCompleteTitle => 'Lesson complete!';

  @override
  String get lessonCheckpointCompleteTitle => 'Unit checkpoint passed!';

  @override
  String lessonCompleteSubtitle(String title) {
    return 'You finished $title.';
  }

  @override
  String get lessonStatAccuracy => 'Accuracy';

  @override
  String get lessonStatTime => 'Time';

  @override
  String get lessonStatExercises => 'Exercises';

  @override
  String get lessonSaveProgressTitle => 'Save your progress';

  @override
  String get lessonSaveProgressBody =>
      'You’re learning as a guest. Create an account later to back up your lessons.';

  @override
  String get lessonSaveProgressAction => 'CREATE ACCOUNT';

  @override
  String get lessonOutOfHeartsTitle => 'You ran out of hearts!';

  @override
  String get lessonOutOfHeartsMessage =>
      'Every mistake costs a heart. Take a breath and give this lesson another try.';

  @override
  String get lessonTryAgain => 'TRY AGAIN';

  @override
  String get lessonTypeTranslateInstruction => 'Type the Spanish translation';

  @override
  String get lessonTypeHint => 'Type in Spanish…';

  @override
  String get lessonFillBlankInstruction => 'Fill in the blank';

  @override
  String get lessonListenTapInstruction => 'Tap what you hear';

  @override
  String get lessonListenTypeInstruction => 'Type what you hear';

  @override
  String get lessonPlayAudio => 'Play audio';

  @override
  String get lessonPlaySlowAudio => 'Play slowly';

  @override
  String get lessonSpeakInstruction => 'Speak this sentence';

  @override
  String get lessonSpeakTapToSpeak => 'TAP TO SPEAK';

  @override
  String get lessonSpeakListening => 'Listening… tap to stop';

  @override
  String get lessonSpeakCantSpeak => 'CAN\'T SPEAK NOW';

  @override
  String get lessonSpeakUnavailable =>
      'Microphone isn’t available right now. You can skip speaking exercises for an hour.';

  @override
  String get lessonSpeakTranscriptLabel => 'You said:';

  @override
  String get lessonStatXp => 'XP earned';

  @override
  String lessonBonusCombo(int xp) {
    return '+$xp combo';
  }

  @override
  String lessonBonusPerfect(int xp) {
    return '+$xp perfect';
  }

  @override
  String lessonGemsEarned(int gems) {
    return '+$gems gems';
  }

  @override
  String progressStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String progressLongestStreak(int count) {
    return 'Longest streak: $count';
  }

  @override
  String get progressDailyGoalTitle => 'Daily goal';

  @override
  String progressDailyGoalProgress(int today, int target) {
    return '$today / $target XP';
  }

  @override
  String get progressDailyGoalMet => 'Daily goal met!';

  @override
  String get progressStreakCalendarTitle => 'Last 7 days';

  @override
  String progressStreakFreezesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count freezes equipped',
      one: '1 freeze equipped',
    );
    return '$_temp0';
  }

  @override
  String get progressBuyFreeze => 'BUY STREAK FREEZE (30 GEMS)';

  @override
  String progressGemsTitle(int count) {
    return '$count Gems';
  }

  @override
  String get progressGemsSubtitle =>
      'Earn gems by completing lessons and perfect sessions.';

  @override
  String progressHeartsTitle(int count) {
    return '$count / 5 Hearts';
  }

  @override
  String get progressHeartsFull => 'Your hearts are full!';

  @override
  String progressHeartsNextRegen(String time) {
    return 'Next heart in $time';
  }

  @override
  String get progressRefillHearts => 'REFILL HEARTS (50 GEMS)';

  @override
  String get progressOutOfHeartsBanner =>
      'You have 0 hearts left. Refill with gems or wait for one to regenerate.';

  @override
  String get practiceTitle => 'Practice';

  @override
  String get practiceLoadingLabel => 'Loading practice hub';

  @override
  String get practiceErrorTitle => 'We couldn\'t load your practice hub';

  @override
  String get practiceEmptyTitle => 'Nothing to review yet';

  @override
  String get practiceEmptyMessage =>
      'Finish your first lesson to unlock spaced repetition, mistakes review, and your vocabulary list.';

  @override
  String get practiceSrsTitle => 'Spaced repetition';

  @override
  String practiceSrsSubtitle(int dueCount) {
    String _temp0 = intl.Intl.pluralLogic(
      dueCount,
      locale: localeName,
      other: '$dueCount words due for review today',
      one: '1 word due for review today',
      zero: 'Review your weakest words to stay sharp',
    );
    return '$_temp0';
  }

  @override
  String get practiceStartButton => 'PRACTICE';

  @override
  String get practiceMistakesTitle => 'Mistakes review';

  @override
  String practiceMistakesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recent mistakes to redo',
      one: '1 recent mistake to redo',
      zero: 'No recent mistakes — great work!',
    );
    return '$_temp0';
  }

  @override
  String get practiceMistakesButton => 'REVIEW MISTAKES';

  @override
  String get practiceVocabTitle => 'Vocabulary';

  @override
  String practiceVocabSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words learned',
      one: '1 word learned',
      zero: 'No words learned yet',
    );
    return '$_temp0';
  }

  @override
  String get practiceVocabButton => 'VIEW WORDS';

  @override
  String get practiceSessionTitle => 'Word review';

  @override
  String get practiceSessionReveal => 'REVEAL ANSWER';

  @override
  String get practiceSessionStillLearning => 'STILL LEARNING';

  @override
  String get practiceSessionGotIt => 'GOT IT!';

  @override
  String get practiceSessionCompleteTitle => 'Practice complete!';

  @override
  String practiceSessionCompleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'You reviewed $_temp0 and earned +1 heart.';
  }

  @override
  String get practiceSessionEmptyTitle => 'No words to practice';

  @override
  String get practiceSessionEmptyMessage =>
      'Complete a lesson first to add words to your practice deck.';

  @override
  String get mistakesReviewTitle => 'Mistakes review';

  @override
  String get mistakesReviewEmptyTitle => 'All caught up!';

  @override
  String get mistakesReviewEmptyMessage =>
      'You have no recent mistakes left to review.';

  @override
  String get mistakesReviewCompleteTitle => 'Mistakes cleared!';

  @override
  String get mistakesReviewCompleteBody =>
      'Nice work turning tricky exercises into strengths.';

  @override
  String get vocabularyTitle => 'Vocabulary';

  @override
  String get vocabularySearchHint => 'Search words…';

  @override
  String get vocabularyEmptyTitle => 'Your vocabulary is empty';

  @override
  String get vocabularyEmptyMessage =>
      'Words from completed lessons will appear here with strength bars and audio.';

  @override
  String get vocabularyNoMatches => 'No words match your search.';

  @override
  String vocabularyStrengthLabel(int percent) {
    return 'Strength $percent%';
  }

  @override
  String get leaguesTitle => 'Leagues';

  @override
  String get leaguesLoadingLabel => 'Loading weekly leaderboard';

  @override
  String get leaguesErrorTitle => 'We couldn\'t load the leaderboard';

  @override
  String leaguesTierName(String tier) {
    return '$tier League';
  }

  @override
  String get leaguesPromotionZone => 'PROMOTION ZONE • TOP 7';

  @override
  String get leaguesDemotionZone => 'DEMOTION ZONE • BOTTOM 5';

  @override
  String get leaguesYouLabel => 'You';

  @override
  String leaguesXpLabel(int xp) {
    return '$xp XP';
  }

  @override
  String leaguesRankSubtitle(int rank) {
    return 'You are #$rank this week';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileLoadingLabel => 'Loading profile';

  @override
  String get profileErrorTitle => 'We couldn\'t load your profile';

  @override
  String get profileGuestName => 'Guest Learner';

  @override
  String profileJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get profileStatsTitle => 'Statistics';

  @override
  String get profileStatTotalXp => 'Total XP';

  @override
  String get profileStatStreak => 'Day streak';

  @override
  String get profileStatLeague => 'League';

  @override
  String get profileStatLessons => 'Lessons';

  @override
  String get profileStatWords => 'Words';

  @override
  String get profileWeeklyXpTitle => 'XP (Last 7 days)';

  @override
  String get profileAchievementsTitle => 'Achievements';

  @override
  String get achievementFirstLessonTitle => 'First Steps';

  @override
  String get achievementFirstLessonDesc => 'Complete your first lesson';

  @override
  String get achievementStreak7Title => 'Wildfire';

  @override
  String get achievementStreak7Desc => 'Reach a 7-day streak';

  @override
  String get achievementXp1000Title => 'XP Champion';

  @override
  String get achievementXp1000Desc => 'Earn 1,000 total XP';

  @override
  String get achievementLessons5Title => 'Steady Learner';

  @override
  String get achievementLessons5Desc => 'Complete 5 lessons';

  @override
  String get achievementWords20Title => 'Word Collector';

  @override
  String get achievementWords20Desc => 'Learn 20 Spanish words';

  @override
  String get achievementUnitMasterTitle => 'Unit Master';

  @override
  String get achievementUnitMasterDesc => 'Pass a unit checkpoint';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLoadingLabel => 'Loading settings';

  @override
  String get settingsErrorTitle => 'We couldn\'t load your settings';

  @override
  String get settingsSectionLearning => 'Learning';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsSpeakingExercises => 'Speaking exercises';

  @override
  String get settingsListeningExercises => 'Listening exercises';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsSectionAccount => 'Account & Data';

  @override
  String get settingsGuestNotice =>
      'You’re learning offline in guest mode. Cloud account sync is not enabled in this build.';

  @override
  String get settingsResetProgress => 'RESET PROGRESS';

  @override
  String get settingsResetTitle => 'Reset local progress?';

  @override
  String get settingsResetMessage =>
      'This clears your XP, streak, completed lessons, and learned words on this device.';

  @override
  String get settingsResetConfirm => 'RESET';

  @override
  String get settingsResetCancel => 'CANCEL';

  @override
  String get settingsResetDone => 'Local progress has been reset.';
}

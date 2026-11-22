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
  String get placeholderLearnTitle => 'Your learning path';

  @override
  String get placeholderLearnMessage => 'Lessons are coming soon.';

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
}

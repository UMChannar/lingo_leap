import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lingo Leap'**
  String get appTitle;

  /// No description provided for @mascotLabel.
  ///
  /// In en, this message translates to:
  /// **'Hop, the Lingo Leap frog'**
  String get mascotLabel;

  /// No description provided for @welcomeChipOne.
  ///
  /// In en, this message translates to:
  /// **'¡Hola!'**
  String get welcomeChipOne;

  /// No description provided for @welcomeChipTwo.
  ///
  /// In en, this message translates to:
  /// **'gracias'**
  String get welcomeChipTwo;

  /// No description provided for @welcomeChipThree.
  ///
  /// In en, this message translates to:
  /// **'el café'**
  String get welcomeChipThree;

  /// No description provided for @welcomeWordmark.
  ///
  /// In en, this message translates to:
  /// **'Lingo Leap'**
  String get welcomeWordmark;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn a language in 5 minutes a day. Free, fun and hop-by-hop.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'GET STARTED'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I ALREADY HAVE AN ACCOUNT'**
  String get welcomeHaveAccount;

  /// No description provided for @accountComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Accounts are coming soon. Start as a guest for now.'**
  String get accountComingSoon;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get continueButton;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'COMING SOON'**
  String get comingSoon;

  /// No description provided for @languageBubble.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn?'**
  String get languageBubble;

  /// No description provided for @languageForEnglishSpeakers.
  ///
  /// In en, this message translates to:
  /// **'For English speakers'**
  String get languageForEnglishSpeakers;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get languageItalian;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get languageJapanese;

  /// No description provided for @reasonBubble.
  ///
  /// In en, this message translates to:
  /// **'Why are you learning {language}?'**
  String reasonBubble(String language);

  /// No description provided for @reasonTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get reasonTravel;

  /// No description provided for @reasonCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get reasonCareer;

  /// No description provided for @reasonSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get reasonSchool;

  /// No description provided for @reasonFun.
  ///
  /// In en, this message translates to:
  /// **'Just for fun'**
  String get reasonFun;

  /// No description provided for @levelBubble.
  ///
  /// In en, this message translates to:
  /// **'Now let’s find the best place to start!'**
  String get levelBubble;

  /// No description provided for @levelScratchTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from scratch'**
  String get levelScratchTitle;

  /// No description provided for @levelScratchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take the easiest lesson of the {language} course'**
  String levelScratchSubtitle(String language);

  /// No description provided for @levelPlacementTitle.
  ///
  /// In en, this message translates to:
  /// **'Find my level'**
  String get levelPlacementTitle;

  /// No description provided for @levelPlacementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a short placement test and skip ahead'**
  String get levelPlacementSubtitle;

  /// No description provided for @goalBubble.
  ///
  /// In en, this message translates to:
  /// **'How much time can you give each day?'**
  String get goalBubble;

  /// No description provided for @goalTitle.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min / day'**
  String goalTitle(int minutes);

  /// No description provided for @goalTagCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get goalTagCasual;

  /// No description provided for @goalTagRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get goalTagRegular;

  /// No description provided for @goalTagSerious.
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get goalTagSerious;

  /// No description provided for @goalTagIntense.
  ///
  /// In en, this message translates to:
  /// **'Intense'**
  String get goalTagIntense;

  /// No description provided for @goalFootnote.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get goalFootnote;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'When should Hop remind you?'**
  String get reminderTitle;

  /// No description provided for @reminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learners with a daily reminder are far more likely to keep their streak.'**
  String get reminderSubtitle;

  /// No description provided for @reminderMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get reminderMorning;

  /// No description provided for @reminderLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get reminderLunch;

  /// No description provided for @reminderEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get reminderEvening;

  /// No description provided for @reminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get reminderCustom;

  /// No description provided for @reminderPick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get reminderPick;

  /// No description provided for @reminderPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get reminderPreviewLabel;

  /// No description provided for @reminderPreviewApp.
  ///
  /// In en, this message translates to:
  /// **'Lingo Leap · {time}'**
  String reminderPreviewApp(String time);

  /// No description provided for @reminderPreviewText.
  ///
  /// In en, this message translates to:
  /// **'Hop says: {minutes} minutes of {language} keeps your streak alive!'**
  String reminderPreviewText(int minutes, String language);

  /// No description provided for @reminderTurnOn.
  ///
  /// In en, this message translates to:
  /// **'TURN ON REMINDERS'**
  String get reminderTurnOn;

  /// No description provided for @reminderNotNow.
  ///
  /// In en, this message translates to:
  /// **'NOT NOW'**
  String get reminderNotNow;

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tabPractice;

  /// No description provided for @tabLeagues.
  ///
  /// In en, this message translates to:
  /// **'Leagues'**
  String get tabLeagues;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @placeholderPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get placeholderPracticeTitle;

  /// No description provided for @placeholderPracticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Review what you have learned. Coming soon.'**
  String get placeholderPracticeMessage;

  /// No description provided for @placeholderLeaguesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leagues'**
  String get placeholderLeaguesTitle;

  /// No description provided for @placeholderLeaguesMessage.
  ///
  /// In en, this message translates to:
  /// **'Compete with other learners. Coming soon.'**
  String get placeholderLeaguesMessage;

  /// No description provided for @placeholderProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get placeholderProfileTitle;

  /// No description provided for @placeholderProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Stats and achievements are coming soon.'**
  String get placeholderProfileMessage;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @pathUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit {unit} · Section 1'**
  String pathUnitLabel(int unit);

  /// No description provided for @pathOpenGuidebook.
  ///
  /// In en, this message translates to:
  /// **'Open guidebook'**
  String get pathOpenGuidebook;

  /// No description provided for @pathStart.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get pathStart;

  /// No description provided for @pathJumpBackIn.
  ///
  /// In en, this message translates to:
  /// **'JUMP BACK IN'**
  String get pathJumpBackIn;

  /// No description provided for @pathLessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}, completed'**
  String pathLessonCompleted(int number);

  /// No description provided for @pathLessonStart.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}, start'**
  String pathLessonStart(int number);

  /// No description provided for @pathLessonContinue.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}, continue'**
  String pathLessonContinue(int number);

  /// No description provided for @pathLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}, locked'**
  String pathLessonLocked(int number);

  /// No description provided for @pathCheckpointCompleted.
  ///
  /// In en, this message translates to:
  /// **'Unit checkpoint, completed'**
  String get pathCheckpointCompleted;

  /// No description provided for @pathCheckpointStart.
  ///
  /// In en, this message translates to:
  /// **'Unit checkpoint, start'**
  String get pathCheckpointStart;

  /// No description provided for @pathCheckpointContinue.
  ///
  /// In en, this message translates to:
  /// **'Unit checkpoint, continue'**
  String get pathCheckpointContinue;

  /// No description provided for @pathCheckpointLocked.
  ///
  /// In en, this message translates to:
  /// **'Unit checkpoint, locked'**
  String get pathCheckpointLocked;

  /// No description provided for @pathLockedLessonMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete the lessons above to unlock this one.'**
  String get pathLockedLessonMessage;

  /// No description provided for @pathLockedCheckpointMessage.
  ///
  /// In en, this message translates to:
  /// **'Finish every lesson in this unit to unlock the checkpoint.'**
  String get pathLockedCheckpointMessage;

  /// No description provided for @pathCourseChipLabel.
  ///
  /// In en, this message translates to:
  /// **'Course: {language}'**
  String pathCourseChipLabel(String language);

  /// No description provided for @pathStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Streak {count} day} other{Streak {count} days}}'**
  String pathStreakLabel(int count);

  /// No description provided for @pathGemsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} gem} other{{count} gems}}'**
  String pathGemsLabel(int count);

  /// No description provided for @pathHeartsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} heart} other{{count} hearts}}'**
  String pathHeartsLabel(int count);

  /// No description provided for @pathErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your path'**
  String get pathErrorTitle;

  /// No description provided for @pathEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet'**
  String get pathEmptyTitle;

  /// No description provided for @pathEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your lessons are not on this device yet. Try again to load them.'**
  String get pathEmptyMessage;

  /// No description provided for @pathLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading your learning path'**
  String get pathLoadingLabel;

  /// No description provided for @guidebookUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit {unit} guidebook'**
  String guidebookUnitLabel(int unit);

  /// No description provided for @guidebookClose.
  ///
  /// In en, this message translates to:
  /// **'Close guidebook'**
  String get guidebookClose;

  /// No description provided for @guidebookKeyPhrases.
  ///
  /// In en, this message translates to:
  /// **'Key phrases'**
  String get guidebookKeyPhrases;

  /// No description provided for @guidebookPlayPhrase.
  ///
  /// In en, this message translates to:
  /// **'Play pronunciation'**
  String get guidebookPlayPhrase;

  /// No description provided for @guidebookGrammarTip.
  ///
  /// In en, this message translates to:
  /// **'Grammar tip'**
  String get guidebookGrammarTip;

  /// No description provided for @guidebookErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the guidebook'**
  String get guidebookErrorTitle;

  /// No description provided for @lessonLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading lesson'**
  String get lessonLoadingLabel;

  /// No description provided for @lessonErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this lesson'**
  String get lessonErrorTitle;

  /// No description provided for @lessonEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exercises available'**
  String get lessonEmptyTitle;

  /// No description provided for @lessonEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'This lesson does not have playable exercises yet.'**
  String get lessonEmptyMessage;

  /// No description provided for @lessonBackToPath.
  ///
  /// In en, this message translates to:
  /// **'BACK TO PATH'**
  String get lessonBackToPath;

  /// No description provided for @lessonClose.
  ///
  /// In en, this message translates to:
  /// **'Close lesson'**
  String get lessonClose;

  /// No description provided for @lessonProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Lesson progress: {percent}%'**
  String lessonProgressLabel(int percent);

  /// No description provided for @lessonRetryBadge.
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS MISTAKE'**
  String get lessonRetryBadge;

  /// No description provided for @lessonCheck.
  ///
  /// In en, this message translates to:
  /// **'CHECK'**
  String get lessonCheck;

  /// No description provided for @lessonContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get lessonContinue;

  /// No description provided for @lessonMcqInstruction.
  ///
  /// In en, this message translates to:
  /// **'Select the correct image'**
  String get lessonMcqInstruction;

  /// No description provided for @lessonWordBankInstruction.
  ///
  /// In en, this message translates to:
  /// **'Translate this sentence'**
  String get lessonWordBankInstruction;

  /// No description provided for @lessonWordBankPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tap words below to build your answer'**
  String get lessonWordBankPlaceholder;

  /// No description provided for @lessonMatchPairsInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap the matching pairs'**
  String get lessonMatchPairsInstruction;

  /// No description provided for @lessonFeedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Nicely done!'**
  String get lessonFeedbackCorrect;

  /// No description provided for @lessonFeedbackCombo.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row!'**
  String lessonFeedbackCombo(int count);

  /// No description provided for @lessonFeedbackTypo.
  ///
  /// In en, this message translates to:
  /// **'Watch out for a small typo:'**
  String get lessonFeedbackTypo;

  /// No description provided for @lessonFeedbackWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get lessonFeedbackWrong;

  /// No description provided for @lessonFeedbackExpectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer:'**
  String get lessonFeedbackExpectedLabel;

  /// No description provided for @lessonQuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Wait, don’t go!'**
  String get lessonQuitTitle;

  /// No description provided for @lessonQuitMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ll lose your progress in this lesson if you quit now.'**
  String get lessonQuitMessage;

  /// No description provided for @lessonQuitKeepLearning.
  ///
  /// In en, this message translates to:
  /// **'KEEP LEARNING'**
  String get lessonQuitKeepLearning;

  /// No description provided for @lessonQuitEndSession.
  ///
  /// In en, this message translates to:
  /// **'END SESSION'**
  String get lessonQuitEndSession;

  /// No description provided for @lessonCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonCompleteTitle;

  /// No description provided for @lessonCheckpointCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit checkpoint passed!'**
  String get lessonCheckpointCompleteTitle;

  /// No description provided for @lessonCompleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You finished {title}.'**
  String lessonCompleteSubtitle(String title);

  /// No description provided for @lessonStatAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get lessonStatAccuracy;

  /// No description provided for @lessonStatTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get lessonStatTime;

  /// No description provided for @lessonStatExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get lessonStatExercises;

  /// No description provided for @lessonSaveProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your progress'**
  String get lessonSaveProgressTitle;

  /// No description provided for @lessonSaveProgressBody.
  ///
  /// In en, this message translates to:
  /// **'You’re learning as a guest. Create an account later to back up your lessons.'**
  String get lessonSaveProgressBody;

  /// No description provided for @lessonSaveProgressAction.
  ///
  /// In en, this message translates to:
  /// **'CREATE ACCOUNT'**
  String get lessonSaveProgressAction;

  /// No description provided for @lessonOutOfHeartsTitle.
  ///
  /// In en, this message translates to:
  /// **'You ran out of hearts!'**
  String get lessonOutOfHeartsTitle;

  /// No description provided for @lessonOutOfHeartsMessage.
  ///
  /// In en, this message translates to:
  /// **'Every mistake costs a heart. Take a breath and give this lesson another try.'**
  String get lessonOutOfHeartsMessage;

  /// No description provided for @lessonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get lessonTryAgain;

  /// No description provided for @lessonTypeTranslateInstruction.
  ///
  /// In en, this message translates to:
  /// **'Type the Spanish translation'**
  String get lessonTypeTranslateInstruction;

  /// No description provided for @lessonTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type in Spanish…'**
  String get lessonTypeHint;

  /// No description provided for @lessonFillBlankInstruction.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get lessonFillBlankInstruction;

  /// No description provided for @lessonListenTapInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap what you hear'**
  String get lessonListenTapInstruction;

  /// No description provided for @lessonListenTypeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Type what you hear'**
  String get lessonListenTypeInstruction;

  /// No description provided for @lessonPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get lessonPlayAudio;

  /// No description provided for @lessonPlaySlowAudio.
  ///
  /// In en, this message translates to:
  /// **'Play slowly'**
  String get lessonPlaySlowAudio;

  /// No description provided for @lessonSpeakInstruction.
  ///
  /// In en, this message translates to:
  /// **'Speak this sentence'**
  String get lessonSpeakInstruction;

  /// No description provided for @lessonSpeakTapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'TAP TO SPEAK'**
  String get lessonSpeakTapToSpeak;

  /// No description provided for @lessonSpeakListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap to stop'**
  String get lessonSpeakListening;

  /// No description provided for @lessonSpeakCantSpeak.
  ///
  /// In en, this message translates to:
  /// **'CAN\'T SPEAK NOW'**
  String get lessonSpeakCantSpeak;

  /// No description provided for @lessonSpeakUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Microphone isn’t available right now. You can skip speaking exercises for an hour.'**
  String get lessonSpeakUnavailable;

  /// No description provided for @lessonSpeakTranscriptLabel.
  ///
  /// In en, this message translates to:
  /// **'You said:'**
  String get lessonSpeakTranscriptLabel;

  /// No description provided for @lessonStatXp.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get lessonStatXp;

  /// No description provided for @lessonBonusCombo.
  ///
  /// In en, this message translates to:
  /// **'+{xp} combo'**
  String lessonBonusCombo(int xp);

  /// No description provided for @lessonBonusPerfect.
  ///
  /// In en, this message translates to:
  /// **'+{xp} perfect'**
  String lessonBonusPerfect(int xp);

  /// No description provided for @lessonGemsEarned.
  ///
  /// In en, this message translates to:
  /// **'+{gems} gems'**
  String lessonGemsEarned(int gems);

  /// No description provided for @progressStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} day streak}}'**
  String progressStreakTitle(int count);

  /// No description provided for @progressLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {count}'**
  String progressLongestStreak(int count);

  /// No description provided for @progressDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get progressDailyGoalTitle;

  /// No description provided for @progressDailyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{today} / {target} XP'**
  String progressDailyGoalProgress(int today, int target);

  /// No description provided for @progressDailyGoalMet.
  ///
  /// In en, this message translates to:
  /// **'Daily goal met!'**
  String get progressDailyGoalMet;

  /// No description provided for @progressStreakCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get progressStreakCalendarTitle;

  /// No description provided for @progressStreakFreezesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 freeze equipped} other{{count} freezes equipped}}'**
  String progressStreakFreezesLabel(int count);

  /// No description provided for @progressBuyFreeze.
  ///
  /// In en, this message translates to:
  /// **'BUY STREAK FREEZE (30 GEMS)'**
  String get progressBuyFreeze;

  /// No description provided for @progressGemsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Gems'**
  String progressGemsTitle(int count);

  /// No description provided for @progressGemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Earn gems by completing lessons and perfect sessions.'**
  String get progressGemsSubtitle;

  /// No description provided for @progressHeartsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} / 5 Hearts'**
  String progressHeartsTitle(int count);

  /// No description provided for @progressHeartsFull.
  ///
  /// In en, this message translates to:
  /// **'Your hearts are full!'**
  String get progressHeartsFull;

  /// No description provided for @progressHeartsNextRegen.
  ///
  /// In en, this message translates to:
  /// **'Next heart in {time}'**
  String progressHeartsNextRegen(String time);

  /// No description provided for @progressRefillHearts.
  ///
  /// In en, this message translates to:
  /// **'REFILL HEARTS (50 GEMS)'**
  String get progressRefillHearts;

  /// No description provided for @progressOutOfHeartsBanner.
  ///
  /// In en, this message translates to:
  /// **'You have 0 hearts left. Refill with gems or wait for one to regenerate.'**
  String get progressOutOfHeartsBanner;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTitle;

  /// No description provided for @practiceLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading practice hub'**
  String get practiceLoadingLabel;

  /// No description provided for @practiceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your practice hub'**
  String get practiceErrorTitle;

  /// No description provided for @practiceEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review yet'**
  String get practiceEmptyTitle;

  /// No description provided for @practiceEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Finish your first lesson to unlock spaced repetition, mistakes review, and your vocabulary list.'**
  String get practiceEmptyMessage;

  /// No description provided for @practiceSrsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaced repetition'**
  String get practiceSrsTitle;

  /// No description provided for @practiceSrsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{dueCount, plural, =0{Review your weakest words to stay sharp} =1{1 word due for review today} other{{dueCount} words due for review today}}'**
  String practiceSrsSubtitle(int dueCount);

  /// No description provided for @practiceStartButton.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE'**
  String get practiceStartButton;

  /// No description provided for @practiceMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistakes review'**
  String get practiceMistakesTitle;

  /// No description provided for @practiceMistakesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recent mistakes — great work!} =1{1 recent mistake to redo} other{{count} recent mistakes to redo}}'**
  String practiceMistakesSubtitle(int count);

  /// No description provided for @practiceMistakesButton.
  ///
  /// In en, this message translates to:
  /// **'REVIEW MISTAKES'**
  String get practiceMistakesButton;

  /// No description provided for @practiceVocabTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get practiceVocabTitle;

  /// No description provided for @practiceVocabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No words learned yet} =1{1 word learned} other{{count} words learned}}'**
  String practiceVocabSubtitle(int count);

  /// No description provided for @practiceVocabButton.
  ///
  /// In en, this message translates to:
  /// **'VIEW WORDS'**
  String get practiceVocabButton;

  /// No description provided for @practiceSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Word review'**
  String get practiceSessionTitle;

  /// No description provided for @practiceSessionReveal.
  ///
  /// In en, this message translates to:
  /// **'REVEAL ANSWER'**
  String get practiceSessionReveal;

  /// No description provided for @practiceSessionStillLearning.
  ///
  /// In en, this message translates to:
  /// **'STILL LEARNING'**
  String get practiceSessionStillLearning;

  /// No description provided for @practiceSessionGotIt.
  ///
  /// In en, this message translates to:
  /// **'GOT IT!'**
  String get practiceSessionGotIt;

  /// No description provided for @practiceSessionCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice complete!'**
  String get practiceSessionCompleteTitle;

  /// No description provided for @practiceSessionCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'You reviewed {count, plural, =1{1 word} other{{count} words}} and earned +1 heart.'**
  String practiceSessionCompleteBody(int count);

  /// No description provided for @practiceSessionEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No words to practice'**
  String get practiceSessionEmptyTitle;

  /// No description provided for @practiceSessionEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete a lesson first to add words to your practice deck.'**
  String get practiceSessionEmptyMessage;

  /// No description provided for @mistakesReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistakes review'**
  String get mistakesReviewTitle;

  /// No description provided for @mistakesReviewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get mistakesReviewEmptyTitle;

  /// No description provided for @mistakesReviewEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You have no recent mistakes left to review.'**
  String get mistakesReviewEmptyMessage;

  /// No description provided for @mistakesReviewCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistakes cleared!'**
  String get mistakesReviewCompleteTitle;

  /// No description provided for @mistakesReviewCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Nice work turning tricky exercises into strengths.'**
  String get mistakesReviewCompleteBody;

  /// No description provided for @vocabularyTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get vocabularyTitle;

  /// No description provided for @vocabularySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search words…'**
  String get vocabularySearchHint;

  /// No description provided for @vocabularyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your vocabulary is empty'**
  String get vocabularyEmptyTitle;

  /// No description provided for @vocabularyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Words from completed lessons will appear here with strength bars and audio.'**
  String get vocabularyEmptyMessage;

  /// No description provided for @vocabularyNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No words match your search.'**
  String get vocabularyNoMatches;

  /// No description provided for @vocabularyStrengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Strength {percent}%'**
  String vocabularyStrengthLabel(int percent);

  /// No description provided for @leaguesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leagues'**
  String get leaguesTitle;

  /// No description provided for @leaguesLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading weekly leaderboard'**
  String get leaguesLoadingLabel;

  /// No description provided for @leaguesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the leaderboard'**
  String get leaguesErrorTitle;

  /// No description provided for @leaguesTierName.
  ///
  /// In en, this message translates to:
  /// **'{tier} League'**
  String leaguesTierName(String tier);

  /// No description provided for @leaguesPromotionZone.
  ///
  /// In en, this message translates to:
  /// **'PROMOTION ZONE • TOP 7'**
  String get leaguesPromotionZone;

  /// No description provided for @leaguesDemotionZone.
  ///
  /// In en, this message translates to:
  /// **'DEMOTION ZONE • BOTTOM 5'**
  String get leaguesDemotionZone;

  /// No description provided for @leaguesYouLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get leaguesYouLabel;

  /// No description provided for @leaguesXpLabel.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String leaguesXpLabel(int xp);

  /// No description provided for @leaguesRankSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are #{rank} this week'**
  String leaguesRankSubtitle(int rank);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading profile'**
  String get profileLoadingLabel;

  /// No description provided for @profileErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your profile'**
  String get profileErrorTitle;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest Learner'**
  String get profileGuestName;

  /// No description provided for @profileJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String profileJoined(String date);

  /// No description provided for @profileStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get profileStatsTitle;

  /// No description provided for @profileStatTotalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get profileStatTotalXp;

  /// No description provided for @profileStatStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get profileStatStreak;

  /// No description provided for @profileStatLeague.
  ///
  /// In en, this message translates to:
  /// **'League'**
  String get profileStatLeague;

  /// No description provided for @profileStatLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get profileStatLessons;

  /// No description provided for @profileStatWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get profileStatWords;

  /// No description provided for @profileWeeklyXpTitle.
  ///
  /// In en, this message translates to:
  /// **'XP (Last 7 days)'**
  String get profileWeeklyXpTitle;

  /// No description provided for @profileAchievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get profileAchievementsTitle;

  /// No description provided for @achievementFirstLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get achievementFirstLessonTitle;

  /// No description provided for @achievementFirstLessonDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first lesson'**
  String get achievementFirstLessonDesc;

  /// No description provided for @achievementStreak7Title.
  ///
  /// In en, this message translates to:
  /// **'Wildfire'**
  String get achievementStreak7Title;

  /// No description provided for @achievementStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak'**
  String get achievementStreak7Desc;

  /// No description provided for @achievementXp1000Title.
  ///
  /// In en, this message translates to:
  /// **'XP Champion'**
  String get achievementXp1000Title;

  /// No description provided for @achievementXp1000Desc.
  ///
  /// In en, this message translates to:
  /// **'Earn 1,000 total XP'**
  String get achievementXp1000Desc;

  /// No description provided for @achievementLessons5Title.
  ///
  /// In en, this message translates to:
  /// **'Steady Learner'**
  String get achievementLessons5Title;

  /// No description provided for @achievementLessons5Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 5 lessons'**
  String get achievementLessons5Desc;

  /// No description provided for @achievementWords20Title.
  ///
  /// In en, this message translates to:
  /// **'Word Collector'**
  String get achievementWords20Title;

  /// No description provided for @achievementWords20Desc.
  ///
  /// In en, this message translates to:
  /// **'Learn 20 Spanish words'**
  String get achievementWords20Desc;

  /// No description provided for @achievementUnitMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit Master'**
  String get achievementUnitMasterTitle;

  /// No description provided for @achievementUnitMasterDesc.
  ///
  /// In en, this message translates to:
  /// **'Pass a unit checkpoint'**
  String get achievementUnitMasterDesc;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading settings'**
  String get settingsLoadingLabel;

  /// No description provided for @settingsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your settings'**
  String get settingsErrorTitle;

  /// No description provided for @settingsSectionLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get settingsSectionLearning;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsDailyReminder;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsSpeakingExercises.
  ///
  /// In en, this message translates to:
  /// **'Speaking exercises'**
  String get settingsSpeakingExercises;

  /// No description provided for @settingsListeningExercises.
  ///
  /// In en, this message translates to:
  /// **'Listening exercises'**
  String get settingsListeningExercises;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & Data'**
  String get settingsSectionAccount;

  /// No description provided for @settingsGuestNotice.
  ///
  /// In en, this message translates to:
  /// **'You’re learning offline in guest mode. Cloud account sync is not enabled in this build.'**
  String get settingsGuestNotice;

  /// No description provided for @settingsResetProgress.
  ///
  /// In en, this message translates to:
  /// **'RESET PROGRESS'**
  String get settingsResetProgress;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset local progress?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetMessage.
  ///
  /// In en, this message translates to:
  /// **'This clears your XP, streak, completed lessons, and learned words on this device.'**
  String get settingsResetMessage;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetCancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get settingsResetCancel;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Local progress has been reset.'**
  String get settingsResetDone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

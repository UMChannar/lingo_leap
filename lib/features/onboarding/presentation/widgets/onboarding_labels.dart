import 'package:flutter/material.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

extension CourseLanguageLabel on CourseLanguage {
  String label(AppLocalizations l10n) => switch (this) {
    CourseLanguage.spanish => l10n.languageSpanish,
    CourseLanguage.french => l10n.languageFrench,
    CourseLanguage.german => l10n.languageGerman,
    CourseLanguage.italian => l10n.languageItalian,
    CourseLanguage.japanese => l10n.languageJapanese,
  };
}

extension LearningReasonLabel on LearningReason {
  String label(AppLocalizations l10n) => switch (this) {
    LearningReason.travel => l10n.reasonTravel,
    LearningReason.career => l10n.reasonCareer,
    LearningReason.school => l10n.reasonSchool,
    LearningReason.fun => l10n.reasonFun,
  };
}

extension DailyGoalLabel on DailyGoal {
  String title(AppLocalizations l10n) => l10n.goalTitle(minutes);

  String tag(AppLocalizations l10n) => switch (this) {
    DailyGoal.casual => l10n.goalTagCasual,
    DailyGoal.regular => l10n.goalTagRegular,
    DailyGoal.serious => l10n.goalTagSerious,
    DailyGoal.intense => l10n.goalTagIntense,
  };
}

extension ReminderTimeLabel on ReminderTime {
  String formatted(BuildContext context) {
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
  }
}

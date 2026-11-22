import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';

class LearningPreferences extends Equatable {
  const LearningPreferences({
    required this.course,
    required this.reason,
    required this.startLevel,
    required this.dailyGoal,
    required this.reminderTime,
    required this.remindersEnabled,
  });

  final CourseLanguage course;
  final LearningReason reason;
  final StartLevel startLevel;
  final DailyGoal dailyGoal;
  final ReminderTime reminderTime;
  final bool remindersEnabled;

  @override
  List<Object?> get props => [
    course,
    reason,
    startLevel,
    dailyGoal,
    reminderTime,
    remindersEnabled,
  ];
}

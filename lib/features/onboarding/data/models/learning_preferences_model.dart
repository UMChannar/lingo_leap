import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';

class LearningPreferencesModel extends Equatable {
  const LearningPreferencesModel({
    required this.courseId,
    required this.learningReason,
    required this.startLevel,
    required this.dailyGoal,
    required this.reminderMinutes,
    required this.remindersEnabled,
  });

  factory LearningPreferencesModel.fromEntity(LearningPreferences e) {
    return LearningPreferencesModel(
      courseId: e.course.courseId,
      learningReason: e.reason.name,
      startLevel: e.startLevel.name,
      dailyGoal: e.dailyGoal.name,
      reminderMinutes: e.reminderTime.minutesSinceMidnight,
      remindersEnabled: e.remindersEnabled,
    );
  }

  factory LearningPreferencesModel.fromMap(Map<String, Object?> map) {
    try {
      return LearningPreferencesModel(
        courseId: map['course_id']! as String,
        learningReason: map['learning_reason']! as String,
        startLevel: map['start_level']! as String,
        dailyGoal: map['daily_goal']! as String,
        reminderMinutes: map['reminder_minutes']! as int,
        remindersEnabled: (map['reminders_enabled']! as int) == 1,
      );
    } on Object {
      throw const CacheException('Malformed learning preferences row');
    }
  }

  final String courseId;
  final String learningReason;
  final String startLevel;
  final String dailyGoal;
  final int reminderMinutes;
  final bool remindersEnabled;

  Map<String, Object?> toMap() => {
    'course_id': courseId,
    'learning_reason': learningReason,
    'start_level': startLevel,
    'daily_goal': dailyGoal,
    'reminder_minutes': reminderMinutes,
    'reminders_enabled': remindersEnabled ? 1 : 0,
  };

  LearningPreferences toEntity() {
    try {
      return LearningPreferences(
        course: CourseLanguage.values.firstWhere((c) => c.courseId == courseId),
        reason: LearningReason.values.byName(learningReason),
        startLevel: StartLevel.values.byName(startLevel),
        dailyGoal: DailyGoal.values.byName(dailyGoal),
        reminderTime: ReminderTime.fromMinutes(reminderMinutes),
        remindersEnabled: remindersEnabled,
      );
    } on Object {
      throw const CacheException('Unknown value in learning preferences');
    }
  }

  @override
  List<Object?> get props => [
    courseId,
    learningReason,
    startLevel,
    dailyGoal,
    reminderMinutes,
    remindersEnabled,
  ];
}

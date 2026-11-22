import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/onboarding/data/models/learning_preferences_model.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';

void main() {
  const entity = LearningPreferences(
    course: CourseLanguage.spanish,
    reason: LearningReason.career,
    startLevel: StartLevel.scratch,
    dailyGoal: DailyGoal.serious,
    reminderTime: ReminderTime(hour: 7, minute: 45),
    remindersEnabled: true,
  );

  test('round trips entity -> map -> entity', () {
    final map = LearningPreferencesModel.fromEntity(entity).toMap();
    expect(map['course_id'], 'es_en');
    expect(map['learning_reason'], 'career');
    expect(map['reminder_minutes'], 465);
    expect(map['reminders_enabled'], 1);
    final back = LearningPreferencesModel.fromMap(map).toEntity();
    expect(back, entity);
  });

  test('unknown reason throws CacheException', () {
    final map = LearningPreferencesModel.fromEntity(entity).toMap()
      ..['learning_reason'] = 'nonsense';
    expect(
      () => LearningPreferencesModel.fromMap(map).toEntity(),
      throwsA(isA<CacheException>()),
    );
  });

  test('malformed row throws CacheException', () {
    expect(
      () => LearningPreferencesModel.fromMap(const {'course_id': 'es_en'}),
      throwsA(isA<CacheException>()),
    );
  });
}

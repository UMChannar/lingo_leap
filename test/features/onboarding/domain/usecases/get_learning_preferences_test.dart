import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/get_learning_preferences.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements OnboardingRepository {}

void main() {
  const prefs = LearningPreferences(
    course: CourseLanguage.spanish,
    reason: LearningReason.travel,
    startLevel: StartLevel.scratch,
    dailyGoal: DailyGoal.regular,
    reminderTime: ReminderTime.morning,
    remindersEnabled: false,
  );

  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  test('returns the stored preferences', () async {
    when(() => repo.getLearningPreferences())
        .thenAnswer((_) async => const Ok(prefs));
    final result = await GetLearningPreferences(repo)(const NoParams());
    expect((result as Ok<LearningPreferences>).value, prefs);
  });

  test('passes failures through', () async {
    when(() => repo.getLearningPreferences())
        .thenAnswer((_) async => const Err(CacheFailure('nope')));
    final result = await GetLearningPreferences(repo)(const NoParams());
    expect((result as Err<LearningPreferences>).failure.message, 'nope');
  });

  test('course language exposes its target language code', () {
    expect(CourseLanguage.spanish.targetLanguageCode, 'ES');
  });
}

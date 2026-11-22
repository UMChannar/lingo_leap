import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements OnboardingRepository {}

LearningPreferences _prefs({
  CourseLanguage course = CourseLanguage.spanish,
  StartLevel level = StartLevel.scratch,
}) {
  return LearningPreferences(
    course: course,
    reason: LearningReason.travel,
    startLevel: level,
    dailyGoal: DailyGoal.regular,
    reminderTime: ReminderTime.evening,
    remindersEnabled: true,
  );
}

void main() {
  late _MockRepo repo;
  late CompleteOnboarding useCase;

  setUpAll(() => registerFallbackValue(_prefs()));

  setUp(() {
    repo = _MockRepo();
    useCase = CompleteOnboarding(repo);
  });

  test('delegates to the repository for valid preferences', () async {
    when(() => repo.completeOnboarding(any()))
        .thenAnswer((_) async => const Ok(null));
    final result = await useCase(_prefs());
    expect(result, isA<Ok<void>>());
    verify(() => repo.completeOnboarding(_prefs())).called(1);
  });

  test('unavailable course returns ValidationFailure', () async {
    final result = await useCase(_prefs(course: CourseLanguage.french));
    expect((result as Err<void>).failure, isA<ValidationFailure>());
    verifyNever(() => repo.completeOnboarding(any()));
  });

  test('unavailable level returns ValidationFailure', () async {
    final result = await useCase(_prefs(level: StartLevel.placement));
    expect((result as Err<void>).failure, isA<ValidationFailure>());
    verifyNever(() => repo.completeOnboarding(any()));
  });
}

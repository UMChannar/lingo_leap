import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:lingo_leap/features/onboarding/data/models/learning_preferences_model.dart';
import 'package:lingo_leap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements OnboardingLocalDataSource {}

void main() {
  const prefs = LearningPreferences(
    course: CourseLanguage.spanish,
    reason: LearningReason.fun,
    startLevel: StartLevel.scratch,
    dailyGoal: DailyGoal.casual,
    reminderTime: ReminderTime.morning,
    remindersEnabled: true,
  );

  late _MockSource source;
  late OnboardingRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(LearningPreferencesModel.fromEntity(prefs));
  });

  setUp(() {
    source = _MockSource();
    repo = OnboardingRepositoryImpl(source);
  });

  test('completeOnboarding returns Ok', () async {
    when(() => source.saveAndMarkComplete(any())).thenAnswer((_) async {});
    expect(await repo.completeOnboarding(prefs), isA<Ok<void>>());
  });

  test('completeOnboarding maps CacheException to CacheFailure', () async {
    when(() => source.saveAndMarkComplete(any()))
        .thenThrow(const CacheException('x'));
    final result = await repo.completeOnboarding(prefs);
    expect((result as Err<void>).failure, isA<CacheFailure>());
  });

  test('isOnboardingComplete returns Ok with the flag', () async {
    when(() => source.isOnboardingComplete()).thenReturn(true);
    final result = await repo.isOnboardingComplete();
    expect((result as Ok<bool>).value, isTrue);
  });

  test('isOnboardingComplete maps errors to CacheFailure', () async {
    when(() => source.isOnboardingComplete())
        .thenThrow(const CacheException('x'));
    final result = await repo.isOnboardingComplete();
    expect((result as Err<bool>).failure, isA<CacheFailure>());
  });

  test('getLearningPreferences returns the stored preferences', () async {
    when(() => source.readPreferences())
        .thenAnswer((_) async => LearningPreferencesModel.fromEntity(prefs));
    final result = await repo.getLearningPreferences();
    expect((result as Ok<LearningPreferences>).value, prefs);
  });

  test('getLearningPreferences returns Err when no row exists', () async {
    when(() => source.readPreferences()).thenAnswer((_) async => null);
    final result = await repo.getLearningPreferences();
    final failure = (result as Err<LearningPreferences>).failure;
    expect(failure, isA<CacheFailure>());
    expect(failure.message, loadFailureMessage);
  });
}

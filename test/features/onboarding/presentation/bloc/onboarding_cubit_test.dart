import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockComplete extends Mock implements CompleteOnboarding {}

void main() {
  late _MockComplete complete;

  setUpAll(() {
    registerFallbackValue(
      const LearningPreferences(
        course: CourseLanguage.spanish,
        reason: LearningReason.fun,
        startLevel: StartLevel.scratch,
        dailyGoal: DailyGoal.regular,
        reminderTime: ReminderTime.evening,
        remindersEnabled: false,
      ),
    );
  });

  setUp(() => complete = _MockComplete());

  OnboardingCubit build() => OnboardingCubit(complete);

  test('has the documented defaults', () {
    final state = build().state;
    expect(state.step, OnboardingStep.language);
    expect(state.course, CourseLanguage.spanish);
    expect(state.reason, isNull);
    expect(state.startLevel, StartLevel.scratch);
    expect(state.dailyGoal, DailyGoal.regular);
    expect(state.reminderTime, ReminderTime.evening);
    expect(state.canContinue, isTrue);
  });

  blocTest<OnboardingCubit, OnboardingState>(
    'reason step cannot continue until a reason is picked',
    build: build,
    act: (c) {
      c.nextStep();
      c.nextStep();
      c.selectReason(LearningReason.travel);
      c.nextStep();
    },
    expect: () => [
      const OnboardingState(step: OnboardingStep.reason),
      const OnboardingState(
        step: OnboardingStep.reason,
        reason: LearningReason.travel,
      ),
      const OnboardingState(
        step: OnboardingStep.level,
        reason: LearningReason.travel,
      ),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'previousStep does nothing on the first step',
    build: build,
    act: (c) => c.previousStep(),
    expect: () => <OnboardingState>[],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'nextStep does nothing on the last step',
    build: build,
    seed: () => const OnboardingState(step: OnboardingStep.reminder),
    act: (c) => c.nextStep(),
    expect: () => <OnboardingState>[],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'unavailable course and level selections are ignored',
    build: build,
    act: (c) {
      c.selectCourse(CourseLanguage.french);
      c.selectStartLevel(StartLevel.placement);
    },
    expect: () => <OnboardingState>[],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'goal and reminder selections update state',
    build: build,
    act: (c) {
      c.selectDailyGoal(DailyGoal.intense);
      c.selectReminderTime(ReminderTime.morning);
    },
    expect: () => [
      const OnboardingState(dailyGoal: DailyGoal.intense),
      const OnboardingState(
        dailyGoal: DailyGoal.intense,
        reminderTime: ReminderTime.morning,
      ),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'submit success emits loading then success',
    build: build,
    seed: () => const OnboardingState(
      step: OnboardingStep.reminder,
      reason: LearningReason.fun,
    ),
    setUp: () =>
        when(() => complete(any())).thenAnswer((_) async => const Ok(null)),
    act: (c) => c.submit(remindersEnabled: true),
    expect: () => [
      isA<OnboardingState>().having(
        (s) => s.status,
        'status',
        OnboardingStatus.loading,
      ),
      isA<OnboardingState>().having(
        (s) => s.status,
        'status',
        OnboardingStatus.success,
      ),
    ],
    verify: (_) {
      final prefs =
          verify(() => complete(captureAny())).captured.single
              as LearningPreferences;
      expect(prefs.remindersEnabled, isTrue);
      expect(prefs.reason, LearningReason.fun);
    },
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'submit failure emits loading then failure',
    build: build,
    seed: () => const OnboardingState(
      step: OnboardingStep.reminder,
      reason: LearningReason.fun,
    ),
    setUp: () =>
        when(() => complete(any()))
            .thenAnswer((_) async => const Err(CacheFailure('nope'))),
    act: (c) => c.submit(remindersEnabled: false),
    expect: () => [
      isA<OnboardingState>().having(
        (s) => s.status,
        'status',
        OnboardingStatus.loading,
      ),
      isA<OnboardingState>()
          .having((s) => s.status, 'status', OnboardingStatus.failure)
          .having((s) => s.failure, 'failure', const CacheFailure('nope')),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'a second submit while loading is ignored',
    build: build,
    seed: () => const OnboardingState(
      step: OnboardingStep.reminder,
      reason: LearningReason.fun,
    ),
    setUp: () {
      final gate = Completer<Result<void>>();
      when(() => complete(any())).thenAnswer((_) => gate.future);
      addTearDown(() {
        if (!gate.isCompleted) gate.complete(const Ok(null));
      });
    },
    act: (c) {
      unawaited(c.submit(remindersEnabled: true));
      unawaited(c.submit(remindersEnabled: true));
    },
    expect: () => [
      isA<OnboardingState>().having(
        (s) => s.status,
        'status',
        OnboardingStatus.loading,
      ),
    ],
    verify: (_) => verify(() => complete(any())).called(1),
  );
}

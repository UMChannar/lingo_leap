import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';
import 'package:lingo_leap/features/course/domain/usecases/seed_course_content.dart';
import 'package:lingo_leap/features/course/domain/usecases/watch_learning_path.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_state.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_reason.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/reminder_time.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/start_level.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/get_learning_preferences.dart';
import 'package:mocktail/mocktail.dart';

import '../../course_fixtures.dart';

class _MockGetPrefs extends Mock implements GetLearningPreferences {}

class _MockSeed extends Mock implements SeedCourseContent {}

class _MockWatch extends Mock implements WatchLearningPath {}

void main() {
  const prefs = LearningPreferences(
    course: CourseLanguage.spanish,
    reason: LearningReason.travel,
    startLevel: StartLevel.scratch,
    dailyGoal: DailyGoal.regular,
    reminderTime: ReminderTime.morning,
    remindersEnabled: false,
  );
  const calculator = PathStateCalculator();
  final fullPath = calculator.build(buildOutline());
  final progressedPath = calculator.build(
    buildOutline(progress: {'es_en.u1.l1': done('es_en.u1.l1')}),
  );
  final emptyPath = calculator.build(buildOutline(unitCount: 0));
  const failure = CacheFailure('nope');

  late _MockGetPrefs getPrefs;
  late _MockSeed seed;
  late _MockWatch watch;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getPrefs = _MockGetPrefs();
    seed = _MockSeed();
    watch = _MockWatch();
    when(() => getPrefs(any())).thenAnswer((_) async => const Ok(prefs));
    when(() => seed(any())).thenAnswer((_) async => const Ok(true));
  });

  PathBloc build() => PathBloc(getPrefs, seed, watch);

  blocTest<PathBloc, PathState>(
    'emits loading then success with the path',
    setUp: () => when(() => watch('es_en'))
        .thenAnswer((_) => Stream<Result<LearningPath>>.value(Ok(fullPath))),
    build: build,
    act: (bloc) => bloc.add(const PathSubscriptionRequested()),
    expect: () => [
      const PathState(status: PathStatus.loading),
      const PathState(
        status: PathStatus.loading,
        course: CourseLanguage.spanish,
      ),
      PathState(
        status: PathStatus.success,
        course: CourseLanguage.spanish,
        path: fullPath,
      ),
    ],
    verify: (_) => verifyNever(() => seed(any())),
  );

  blocTest<PathBloc, PathState>(
    'emits empty when the path has no lessons',
    setUp: () => when(() => watch('es_en'))
        .thenAnswer((_) => Stream<Result<LearningPath>>.value(Ok(emptyPath))),
    build: build,
    act: (bloc) => bloc.add(const PathSubscriptionRequested()),
    expect: () => [
      const PathState(status: PathStatus.loading),
      const PathState(
        status: PathStatus.loading,
        course: CourseLanguage.spanish,
      ),
      PathState(
        status: PathStatus.empty,
        course: CourseLanguage.spanish,
        path: emptyPath,
      ),
    ],
  );

  blocTest<PathBloc, PathState>(
    'emits failure when the preferences cannot be read',
    setUp: () =>
        when(() => getPrefs(any())).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (bloc) => bloc.add(const PathSubscriptionRequested()),
    expect: () => [
      const PathState(status: PathStatus.loading),
      const PathState(status: PathStatus.failure, failure: failure),
    ],
    verify: (_) => verifyNever(() => watch(any())),
  );

  blocTest<PathBloc, PathState>(
    'emits failure when the stream reports an error',
    setUp: () => when(
      () => watch('es_en'),
    ).thenAnswer((_) => Stream<Result<LearningPath>>.value(const Err(failure))),
    build: build,
    act: (bloc) => bloc.add(const PathSubscriptionRequested()),
    expect: () => [
      const PathState(status: PathStatus.loading),
      const PathState(
        status: PathStatus.loading,
        course: CourseLanguage.spanish,
      ),
      const PathState(
        status: PathStatus.failure,
        course: CourseLanguage.spanish,
        failure: failure,
      ),
    ],
  );

  blocTest<PathBloc, PathState>(
    'updates the path each time the stream re-emits',
    setUp: () => when(() => watch('es_en')).thenAnswer(
      (_) => Stream<Result<LearningPath>>.fromIterable([
        Ok(fullPath),
        Ok(progressedPath),
      ]),
    ),
    build: build,
    act: (bloc) => bloc.add(const PathSubscriptionRequested()),
    skip: 2,
    expect: () => [
      PathState(
        status: PathStatus.success,
        course: CourseLanguage.spanish,
        path: fullPath,
      ),
      PathState(
        status: PathStatus.success,
        course: CourseLanguage.spanish,
        path: progressedPath,
      ),
    ],
  );

  blocTest<PathBloc, PathState>(
    'a retry reseeds before it resubscribes',
    setUp: () => when(() => watch('es_en'))
        .thenAnswer((_) => Stream<Result<LearningPath>>.value(Ok(fullPath))),
    build: build,
    act: (bloc) => bloc.add(const PathRetried()),
    verify: (bloc) {
      verifyInOrder([() => seed('es_en'), () => watch('es_en')]);
      expect(bloc.state.status, PathStatus.success);
    },
  );

  blocTest<PathBloc, PathState>(
    'a retry whose reseed fails ends in failure without watching',
    setUp: () =>
        when(() => seed('es_en')).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (bloc) => bloc.add(const PathRetried()),
    expect: () => [
      const PathState(status: PathStatus.loading),
      const PathState(
        status: PathStatus.loading,
        course: CourseLanguage.spanish,
      ),
      const PathState(
        status: PathStatus.failure,
        course: CourseLanguage.spanish,
        failure: failure,
      ),
    ],
    verify: (_) => verifyNever(() => watch(any())),
  );
}

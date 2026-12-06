import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/usecases/buy_streak_freeze.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/refill_hearts_with_gems.dart';
import 'package:lingo_leap/features/progress/domain/usecases/watch_user_progress.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchUserProgress extends Mock implements WatchUserProgress {}

class _MockGetUserProgress extends Mock implements GetUserProgress {}

class _MockRefillHeartsWithGems extends Mock implements RefillHeartsWithGems {}

class _MockBuyStreakFreeze extends Mock implements BuyStreakFreeze {}

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  late WatchUserProgress watchProgress;
  late GetUserProgress getProgress;
  late RefillHeartsWithGems refillHearts;
  late BuyStreakFreeze buyStreakFreeze;
  final now = DateTime.utc(2026, 3, 10, 12);

  const sampleProgress = UserProgress(
    totalXp: 40,
    dailyGoalXp: 20,
    todayXp: 20,
    gems: 80,
    hearts: 5,
    heartsLastRegenAt: null,
    streakCurrent: 3,
    streakLongest: 5,
    streakLastActiveDate: '2026-03-10',
    streakFreezes: 0,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchProgress = _MockWatchUserProgress();
    getProgress = _MockGetUserProgress();
    refillHearts = _MockRefillHeartsWithGems();
    buyStreakFreeze = _MockBuyStreakFreeze();
  });

  ProgressCubit buildCubit() => ProgressCubit(
    watchProgress,
    getProgress,
    refillHearts,
    buyStreakFreeze,
    const HeartsCalculator(),
    _FixedClock(now),
  );

  blocTest<ProgressCubit, ProgressState>(
    'emits loading then success when watchProgress yields UserProgress',
    build: () {
      when(() => watchProgress(any()))
          .thenAnswer((_) => Stream.value(const Ok(sampleProgress)));
      return buildCubit();
    },
    act: (cubit) => cubit.start(),
    expect: () => [
      const ProgressState(status: ProgressStatus.loading),
      const ProgressState(
        status: ProgressStatus.success,
        progress: sampleProgress,
      ),
    ],
  );

  blocTest<ProgressCubit, ProgressState>(
    'buyStreakFreeze emits updated progress on success',
    build: () {
      const updated = UserProgress(
        totalXp: 40,
        dailyGoalXp: 20,
        todayXp: 20,
        gems: 50,
        hearts: 5,
        heartsLastRegenAt: null,
        streakCurrent: 3,
        streakLongest: 5,
        streakLastActiveDate: '2026-03-10',
        streakFreezes: 1,
      );
      when(() => buyStreakFreeze(any()))
          .thenAnswer((_) async => const Ok(updated));
      return buildCubit();
    },
    act: (cubit) => cubit.buyStreakFreeze(),
    expect: () => [
      const ProgressState(isBusy: true),
      const ProgressState(
        status: ProgressStatus.success,
        progress: UserProgress(
          totalXp: 40,
          dailyGoalXp: 20,
          todayXp: 20,
          gems: 50,
          hearts: 5,
          heartsLastRegenAt: null,
          streakCurrent: 3,
          streakLongest: 5,
          streakLastActiveDate: '2026-03-10',
          streakFreezes: 1,
        ),
        isBusy: false,
      ),
    ],
  );

  blocTest<ProgressCubit, ProgressState>(
    'refillHearts surfaces ValidationFailure when gems are insufficient',
    build: () {
      when(() => refillHearts(any())).thenAnswer(
        (_) async => const Err(ValidationFailure('Not enough gems')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.refillHearts(),
    expect: () => [
      const ProgressState(isBusy: true),
      const ProgressState(
        actionFailure: ValidationFailure('Not enough gems'),
        isBusy: false,
      ),
    ],
  );
}

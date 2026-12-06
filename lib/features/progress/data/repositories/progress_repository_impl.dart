import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/repositories/progress_repository.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._localDataSource);

  final ProgressLocalDataSource _localDataSource;

  @override
  Stream<Result<UserProgress>> watchProgress() =>
      guardStream(_localDataSource.watchProgress);

  @override
  Future<Result<UserProgress>> getProgress() =>
      guard(_localDataSource.getProgress, cacheMessage: loadFailureMessage);

  @override
  Future<Result<int>> consumeHeart() => guard(_localDataSource.consumeHeart);

  @override
  Future<Result<int>> earnPracticeHeart() =>
      guard(_localDataSource.earnPracticeHeart);

  @override
  Future<Result<LessonRewardResult>> recordLessonReward(
    RecordLessonRewardParams params,
  ) => guard(() => _localDataSource.recordLessonReward(params));

  @override
  Future<Result<UserProgress>> refillHeartsWithGems() async {
    final currentResult = await getProgress();
    if (currentResult case Err(:final failure)) return Err(failure);
    final current = (currentResult as Ok<UserProgress>).value;

    if (current.hearts >= HeartsCalculator.maxHearts) {
      return const Err(ValidationFailure('Your hearts are already full.'));
    }
    if (current.gems < HeartsCalculator.refillCostGems) {
      return const Err(
        ValidationFailure('You need 50 gems to refill your hearts.'),
      );
    }

    return guard(() async {
      await _localDataSource.refillHeartsWithGems(
        costGems: HeartsCalculator.refillCostGems,
      );
      return _localDataSource.getProgress();
    });
  }

  @override
  Future<Result<UserProgress>> buyStreakFreezeWithGems() async {
    final currentResult = await getProgress();
    if (currentResult case Err(:final failure)) return Err(failure);
    final current = (currentResult as Ok<UserProgress>).value;

    if (current.streakFreezes >= StreakService.maxFreezes) {
      return const Err(
        ValidationFailure('You already hold the maximum number of freezes.'),
      );
    }
    if (current.gems < StreakService.freezeCostGems) {
      return const Err(
        ValidationFailure('You need 30 gems to buy a streak freeze.'),
      );
    }

    return guard(() async {
      await _localDataSource.buyStreakFreezeWithGems(
        costGems: StreakService.freezeCostGems,
      );
      return _localDataSource.getProgress();
    });
  }
}

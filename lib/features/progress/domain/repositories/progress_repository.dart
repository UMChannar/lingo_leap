import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';

abstract interface class ProgressRepository {
  Stream<Result<UserProgress>> watchProgress();

  Future<Result<UserProgress>> getProgress();

  Future<Result<int>> consumeHeart();

  Future<Result<int>> earnPracticeHeart();

  Future<Result<LessonRewardResult>> recordLessonReward(
    RecordLessonRewardParams params,
  );

  Future<Result<UserProgress>> refillHeartsWithGems();

  Future<Result<UserProgress>> buyStreakFreezeWithGems();
}

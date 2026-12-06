import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/repositories/progress_repository.dart';

class RecordLessonReward
    implements UseCase<LessonRewardResult, RecordLessonRewardParams> {
  const RecordLessonReward(this._repository);

  final ProgressRepository _repository;

  @override
  Future<Result<LessonRewardResult>> call(RecordLessonRewardParams params) =>
      _repository.recordLessonReward(params);
}

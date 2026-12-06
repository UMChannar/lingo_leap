import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class GetMistakeExercises implements UseCase<List<Exercise>, int> {
  const GetMistakeExercises(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<List<Exercise>>> call(int limit) =>
      _repository.getMistakeExercises(limit: limit);
}

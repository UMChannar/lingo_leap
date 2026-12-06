import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class ClearMistake implements UseCase<void, String> {
  const ClearMistake(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<void>> call(String exerciseId) =>
      _repository.clearMistake(exerciseId);
}

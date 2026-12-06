import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class RecordMistake implements UseCase<void, RecordMistakeParams> {
  const RecordMistake(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<void>> call(RecordMistakeParams params) =>
      _repository.recordMistake(params);
}

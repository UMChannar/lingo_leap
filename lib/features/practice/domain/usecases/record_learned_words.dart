import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class RecordLearnedWords implements UseCase<void, RecordLearnedWordsParams> {
  const RecordLearnedWords(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<void>> call(RecordLearnedWordsParams params) =>
      _repository.recordLearnedWords(params);
}

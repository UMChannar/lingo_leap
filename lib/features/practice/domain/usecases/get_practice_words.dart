import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class GetPracticeWords implements UseCase<List<LearnedWord>, int> {
  const GetPracticeWords(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<List<LearnedWord>>> call(int limit) =>
      _repository.getPracticeWords(limit: limit);
}

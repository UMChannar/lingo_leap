import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class WatchVocabulary implements StreamUseCase<List<LearnedWord>, NoParams> {
  const WatchVocabulary(this._repository);

  final PracticeRepository _repository;

  @override
  Stream<Result<List<LearnedWord>>> call(NoParams params) =>
      _repository.watchVocabulary();
}

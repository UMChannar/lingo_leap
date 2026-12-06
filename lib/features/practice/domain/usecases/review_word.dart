import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class ReviewWord implements UseCase<LearnedWord, ReviewWordParams> {
  const ReviewWord(this._repository);

  final PracticeRepository _repository;

  @override
  Future<Result<LearnedWord>> call(ReviewWordParams params) =>
      _repository.reviewWord(params);
}

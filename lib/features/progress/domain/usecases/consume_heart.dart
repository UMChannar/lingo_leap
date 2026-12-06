import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/progress/domain/repositories/progress_repository.dart';

class ConsumeHeart implements UseCase<int, NoParams> {
  const ConsumeHeart(this._repository);

  final ProgressRepository _repository;

  @override
  Future<Result<int>> call(NoParams params) => _repository.consumeHeart();
}

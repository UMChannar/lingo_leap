import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/repositories/progress_repository.dart';

class WatchUserProgress implements StreamUseCase<UserProgress, NoParams> {
  const WatchUserProgress(this._repository);

  final ProgressRepository _repository;

  @override
  Stream<Result<UserProgress>> call(NoParams params) =>
      _repository.watchProgress();
}

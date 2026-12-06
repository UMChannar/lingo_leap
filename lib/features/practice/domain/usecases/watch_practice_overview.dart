import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class WatchPracticeOverview
    implements StreamUseCase<PracticeOverview, NoParams> {
  const WatchPracticeOverview(this._repository);

  final PracticeRepository _repository;

  @override
  Stream<Result<PracticeOverview>> call(NoParams params) =>
      _repository.watchOverview();
}

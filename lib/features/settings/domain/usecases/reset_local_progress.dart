import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';

class ResetLocalProgress implements UseCase<void, NoParams> {
  const ResetLocalProgress(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) =>
      _repository.resetLocalProgress();
}

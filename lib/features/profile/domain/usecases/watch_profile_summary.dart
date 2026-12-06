import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';
import 'package:lingo_leap/features/profile/domain/repositories/profile_repository.dart';

class WatchProfileSummary implements StreamUseCase<ProfileSummary, NoParams> {
  const WatchProfileSummary(this._repository);

  final ProfileRepository _repository;

  @override
  Stream<Result<ProfileSummary>> call(NoParams params) =>
      _repository.watchProfile();
}

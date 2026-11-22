import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';

class GetUnitGuidebook implements UseCase<UnitGuidebook, String> {
  const GetUnitGuidebook(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<UnitGuidebook>> call(String unitId) =>
      _repository.getUnitGuidebook(unitId);
}

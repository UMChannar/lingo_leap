import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';

class SeedCourseContent implements UseCase<bool, String> {
  const SeedCourseContent(this._repository);

  final CourseRepository _repository;

  @override
  Future<Result<bool>> call(String courseId) =>
      _repository.seedCourseContent(courseId);
}

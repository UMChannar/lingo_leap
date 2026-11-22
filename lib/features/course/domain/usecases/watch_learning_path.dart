import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';

class WatchLearningPath implements StreamUseCase<LearningPath, String> {
  const WatchLearningPath(this._repository, this._calculator);

  final CourseRepository _repository;
  final PathStateCalculator _calculator;

  @override
  Stream<Result<LearningPath>> call(String courseId) {
    return _repository
        .watchCourseOutline(courseId)
        .map(
          (result) => switch (result) {
            Ok(:final value) => Ok(_calculator.build(value)),
            Err(:final failure) => Err(failure),
          },
        );
  }
}

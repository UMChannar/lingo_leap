import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';

class MarkLessonStarted implements UseCase<void, LessonProgressParams> {
  const MarkLessonStarted(this._repository);

  final LessonRepository _repository;

  @override
  Future<Result<void>> call(LessonProgressParams params) {
    return _repository.markLessonStarted(
      lessonId: params.lessonId,
      courseId: params.courseId,
    );
  }
}

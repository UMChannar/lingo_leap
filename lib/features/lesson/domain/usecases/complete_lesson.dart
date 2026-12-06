import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';

class CompleteLesson implements UseCase<bool, LessonProgressParams> {
  const CompleteLesson(this._repository);

  final LessonRepository _repository;

  @override
  Future<Result<bool>> call(LessonProgressParams params) {
    return _repository.recordLessonCompleted(
      lessonId: params.lessonId,
      courseId: params.courseId,
    );
  }
}

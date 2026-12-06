import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';

abstract interface class LessonRepository {
  Future<Result<LessonContent>> getLessonContent(String lessonId);

  Future<Result<void>> markLessonStarted({
    required String lessonId,
    required String courseId,
  });

  /// Records a lesson completion and returns `true` if this was the learner's
  /// first completed lesson in the course.
  Future<Result<bool>> recordLessonCompleted({
    required String lessonId,
    required String courseId,
  });
}

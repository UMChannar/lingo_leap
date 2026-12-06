import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';

class LessonRepositoryImpl implements LessonRepository {
  const LessonRepositoryImpl(this._local);

  final LessonLocalDataSource _local;

  @override
  Future<Result<LessonContent>> getLessonContent(String lessonId) => guard(
    () => _local.getLessonContent(lessonId),
    cacheMessage: loadFailureMessage,
  );

  @override
  Future<Result<void>> markLessonStarted({
    required String lessonId,
    required String courseId,
  }) => guard(
    () => _local.markLessonStarted(lessonId: lessonId, courseId: courseId),
  );

  @override
  Future<Result<bool>> recordLessonCompleted({
    required String lessonId,
    required String courseId,
  }) => guard(
    () => _local.recordLessonCompleted(lessonId: lessonId, courseId: courseId),
  );
}

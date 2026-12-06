import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/services/supported_exercises.dart';

class LoadLesson implements UseCase<LessonContent, String> {
  const LoadLesson(this._repository);

  final LessonRepository _repository;

  @override
  Future<Result<LessonContent>> call(String lessonId) async {
    final result = await _repository.getLessonContent(lessonId);
    return switch (result) {
      Ok(:final value) => Ok(
        value.copyWith(
          exercises: value.exercises.where(isExerciseSupported).toList(),
        ),
      ),
      Err(:final failure) => Err(failure),
    };
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:mocktail/mocktail.dart';

class _MockLessonRepository extends Mock implements LessonRepository {}

void main() {
  late LessonRepository repository;
  late CompleteLesson useCase;

  setUp(() {
    repository = _MockLessonRepository();
    useCase = CompleteLesson(repository);
  });

  test('delegates to repository.recordLessonCompleted', () async {
    when(
      () => repository.recordLessonCompleted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
    ).thenAnswer((_) async => const Ok(true));

    final result = await useCase(
      const LessonProgressParams(lessonId: 'es_en.u1.l1', courseId: 'es_en'),
    );

    expect(result, const Ok(true));
    verify(
      () => repository.recordLessonCompleted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
    ).called(1);
  });
}

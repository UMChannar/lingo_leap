import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:mocktail/mocktail.dart';

class _MockLessonRepository extends Mock implements LessonRepository {}

void main() {
  late LessonRepository repository;
  late MarkLessonStarted useCase;

  setUp(() {
    repository = _MockLessonRepository();
    useCase = MarkLessonStarted(repository);
  });

  test('delegates to repository.markLessonStarted', () async {
    when(
      () => repository.markLessonStarted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
    ).thenAnswer((_) async => const Ok(null));

    final result = await useCase(
      const LessonProgressParams(lessonId: 'es_en.u1.l1', courseId: 'es_en'),
    );

    expect(result, const Ok<void>(null));
    verify(
      () => repository.markLessonStarted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
    ).called(1);
  });
}

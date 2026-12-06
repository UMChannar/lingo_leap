import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:mocktail/mocktail.dart';

import '../../lesson_fixtures.dart';

class _MockLessonRepository extends Mock implements LessonRepository {}

void main() {
  late LessonRepository repository;
  late LoadLesson useCase;

  setUp(() {
    repository = _MockLessonRepository();
    useCase = LoadLesson(repository);
  });

  test('filters out exercise subtypes not supported in M3', () async {
    final full = sampleLessonContent(
      exercises: [
        mcqExercise,
        unsupportedTypeExercise,
        wordBankExercise,
        matchPairsExercise,
      ],
    );
    when(() => repository.getLessonContent('es_en.u1.l1'))
        .thenAnswer((_) async => Ok(full));

    final result = await useCase('es_en.u1.l1');

    expect(
      result,
      isA<Ok<LessonContent>>().having(
        (ok) => ok.value,
        'value',
        sampleLessonContent(
          exercises: [mcqExercise, wordBankExercise, matchPairsExercise],
        ),
      ),
    );
  });

  test('propagates repository failure', () async {
    const failure = CacheFailure('boom');
    when(() => repository.getLessonContent('missing'))
        .thenAnswer((_) async => const Err(failure));

    final result = await useCase('missing');

    expect(
      result,
      isA<Err<LessonContent>>().having(
        (err) => err.failure,
        'failure',
        failure,
      ),
    );
  });
}

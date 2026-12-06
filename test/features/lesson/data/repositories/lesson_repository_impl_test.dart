import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:lingo_leap/features/lesson/data/repositories/lesson_repository_impl.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:mocktail/mocktail.dart';

import '../../lesson_fixtures.dart';

class _MockLessonLocalDataSource extends Mock
    implements LessonLocalDataSource {}

void main() {
  late LessonLocalDataSource local;
  late LessonRepositoryImpl repository;

  setUp(() {
    local = _MockLessonLocalDataSource();
    repository = LessonRepositoryImpl(local);
  });

  test('getLessonContent returns Ok on success', () async {
    final content = sampleLessonContent();
    when(() => local.getLessonContent('es_en.u1.l1'))
        .thenAnswer((_) async => content);

    final result = await repository.getLessonContent('es_en.u1.l1');

    expect(
      result,
      isA<Ok<LessonContent>>().having((ok) => ok.value, 'value', content),
    );
  });

  test('getLessonContent maps CacheException to loadFailureMessage', () async {
    when(() => local.getLessonContent('missing'))
        .thenThrow(const CacheException('not found'));

    final result = await repository.getLessonContent('missing');

    expect(
      result,
      isA<Err<LessonContent>>().having(
        (err) => err.failure,
        'failure',
        const CacheFailure(loadFailureMessage),
      ),
    );
  });

  test('markLessonStarted maps CacheException to CacheFailure', () async {
    when(
      () => local.markLessonStarted(lessonId: 'es_en.u1.l1', courseId: 'es_en'),
    ).thenThrow(const CacheException('disk full'));

    final result = await repository.markLessonStarted(
      lessonId: 'es_en.u1.l1',
      courseId: 'es_en',
    );

    expect(
      result,
      isA<Err<void>>().having(
        (err) => err.failure,
        'failure',
        const CacheFailure(cacheFailureMessage),
      ),
    );
  });

  test('recordLessonCompleted returns Ok(bool) and maps errors', () async {
    when(
      () => local.recordLessonCompleted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
    ).thenAnswer((_) async => true);

    expect(
      await repository.recordLessonCompleted(
        lessonId: 'es_en.u1.l1',
        courseId: 'es_en',
      ),
      isA<Ok<bool>>().having((ok) => ok.value, 'value', isTrue),
    );

    when(
      () => local.recordLessonCompleted(
        lessonId: 'es_en.u1.l2',
        courseId: 'es_en',
      ),
    ).thenThrow(const CacheException('write failed'));

    expect(
      await repository.recordLessonCompleted(
        lessonId: 'es_en.u1.l2',
        courseId: 'es_en',
      ),
      isA<Err<bool>>().having(
        (err) => err.failure,
        'failure',
        const CacheFailure(cacheFailureMessage),
      ),
    );
  });
}

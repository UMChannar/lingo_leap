import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';
import 'package:lingo_leap/features/course/domain/usecases/watch_learning_path.dart';
import 'package:mocktail/mocktail.dart';

import '../../course_fixtures.dart';

class _MockRepo extends Mock implements CourseRepository {}

void main() {
  late _MockRepo repo;
  late WatchLearningPath useCase;

  setUp(() {
    repo = _MockRepo();
    useCase = WatchLearningPath(repo, const PathStateCalculator());
  });

  test('maps each outline to a learning path', () async {
    final outline = buildOutline();
    when(() => repo.watchCourseOutline('es_en'))
        .thenAnswer((_) => Stream<Result<CourseOutline>>.value(Ok(outline)));

    final results = await useCase('es_en').toList();

    final path = (results.single as Ok<LearningPath>).value;
    expect(path.currentLessonId, 'es_en.u1.l1');
    expect(path, const PathStateCalculator().build(outline));
  });

  test('passes failures through', () async {
    when(() => repo.watchCourseOutline('es_en')).thenAnswer(
      (_) =>
          Stream<Result<CourseOutline>>.value(const Err(CacheFailure('bad'))),
    );
    final results = await useCase('es_en').toList();
    expect((results.single as Err<LearningPath>).failure.message, 'bad');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';
import 'package:lingo_leap/features/course/domain/usecases/seed_course_content.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements CourseRepository {}

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  test('returns whether content was imported', () async {
    when(() => repo.seedCourseContent('es_en'))
        .thenAnswer((_) async => const Ok(true));
    final result = await SeedCourseContent(repo)('es_en');
    expect((result as Ok<bool>).value, isTrue);
  });

  test('passes failures through', () async {
    when(() => repo.seedCourseContent('es_en'))
        .thenAnswer((_) async => const Err(CacheFailure('bad')));
    final result = await SeedCourseContent(repo)('es_en');
    expect((result as Err<bool>).failure.message, 'bad');
  });
}

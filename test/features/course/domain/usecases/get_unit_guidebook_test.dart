import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';
import 'package:lingo_leap/features/course/domain/usecases/get_unit_guidebook.dart';
import 'package:mocktail/mocktail.dart';

import '../../course_fixtures.dart';

class _MockRepo extends Mock implements CourseRepository {}

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  test('returns the guidebook for the unit', () async {
    when(() => repo.getUnitGuidebook('es_en.u1'))
        .thenAnswer((_) async => const Ok(sampleGuidebook));
    final result = await GetUnitGuidebook(repo)('es_en.u1');
    expect((result as Ok<UnitGuidebook>).value, sampleGuidebook);
  });

  test('passes failures through', () async {
    when(() => repo.getUnitGuidebook('x'))
        .thenAnswer((_) async => const Err(CacheFailure('missing')));
    final result = await GetUnitGuidebook(repo)('x');
    expect((result as Err<UnitGuidebook>).failure.message, 'missing');
  });
}

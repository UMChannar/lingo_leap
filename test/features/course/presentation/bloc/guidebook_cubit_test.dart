import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/usecases/get_unit_guidebook.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_cubit.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../course_fixtures.dart';

class _MockGetGuidebook extends Mock implements GetUnitGuidebook {}

void main() {
  late _MockGetGuidebook getGuidebook;

  setUp(() => getGuidebook = _MockGetGuidebook());

  blocTest<GuidebookCubit, GuidebookState>(
    'load emits loading then success',
    setUp: () =>
        when(() => getGuidebook('es_en.u1'))
            .thenAnswer((_) async => const Ok(sampleGuidebook)),
    build: () => GuidebookCubit(getGuidebook),
    act: (cubit) => cubit.load('es_en.u1'),
    expect: () => [
      const GuidebookState(status: GuidebookStatus.loading),
      const GuidebookState(
        status: GuidebookStatus.success,
        guidebook: sampleGuidebook,
      ),
    ],
  );

  blocTest<GuidebookCubit, GuidebookState>(
    'load emits failure for an unknown unit',
    setUp: () =>
        when(() => getGuidebook('missing'))
            .thenAnswer((_) async => const Err(CacheFailure('nope'))),
    build: () => GuidebookCubit(getGuidebook),
    act: (cubit) => cubit.load('missing'),
    expect: () => [
      const GuidebookState(status: GuidebookStatus.loading),
      const GuidebookState(
        status: GuidebookStatus.failure,
        failure: CacheFailure('nope'),
      ),
    ],
  );
}

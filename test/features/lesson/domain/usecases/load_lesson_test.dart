import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:mocktail/mocktail.dart';

import '../../lesson_fixtures.dart';

class _MockLessonRepository extends Mock implements LessonRepository {}

class _MockPreferencesService extends Mock implements PreferencesService {}

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  late LessonRepository repository;
  late PreferencesService preferences;
  late LoadLesson useCase;
  final now = DateTime.utc(2026, 3, 1, 12);

  setUp(() {
    repository = _MockLessonRepository();
    preferences = _MockPreferencesService();
    when(() => preferences.speakDisabledUntil).thenReturn(null);
    when(() => preferences.speakingExercisesEnabled).thenReturn(true);
    when(() => preferences.listeningExercisesEnabled).thenReturn(true);
    useCase = LoadLesson(repository, preferences, _FixedClock(now));
  });

  test('keeps all 8 exercise subtypes when speaking is enabled', () async {
    final allExercises = [
      mcqExercise,
      wordBankExercise,
      matchPairsExercise,
      typeTranslateExercise,
      fillBlankExercise,
      listenTapExercise,
      listenTypeExercise,
      speakExercise,
    ];
    final full = sampleLessonContent(exercises: allExercises);
    when(() => repository.getLessonContent('es_en.u1.l1'))
        .thenAnswer((_) async => Ok(full));

    final result = await useCase('es_en.u1.l1');

    expect(
      result,
      isA<Ok<LessonContent>>().having(
        (ok) => ok.value.exercises,
        'exercises',
        allExercises,
      ),
    );
  });

  test(
    'filters out SpeakExercise while speakDisabledUntil is in the future',
    () async {
      when(() => preferences.speakDisabledUntil)
          .thenReturn(now.add(const Duration(minutes: 45)));
      final full = sampleLessonContent(
        exercises: [mcqExercise, speakExercise, fillBlankExercise],
      );
      when(() => repository.getLessonContent('es_en.u1.l1'))
          .thenAnswer((_) async => Ok(full));

      final result = await useCase('es_en.u1.l1');

      expect(
        result,
        isA<Ok<LessonContent>>().having(
          (ok) => ok.value.exercises,
          'exercises',
          [mcqExercise, fillBlankExercise],
        ),
      );
    },
  );

  test('keeps SpeakExercise once speakDisabledUntil has elapsed', () async {
    when(() => preferences.speakDisabledUntil)
        .thenReturn(now.subtract(const Duration(minutes: 1)));
    final full = sampleLessonContent(exercises: [mcqExercise, speakExercise]);
    when(() => repository.getLessonContent('es_en.u1.l1'))
        .thenAnswer((_) async => Ok(full));

    final result = await useCase('es_en.u1.l1');

    expect(
      result,
      isA<Ok<LessonContent>>().having((ok) => ok.value.exercises, 'exercises', [
        mcqExercise,
        speakExercise,
      ]),
    );
  });

  test(
    'filters out speaking and listening exercises when disabled in settings',
    () async {
      when(() => preferences.speakingExercisesEnabled).thenReturn(false);
      when(() => preferences.listeningExercisesEnabled).thenReturn(false);
      final full = sampleLessonContent(
        exercises: [
          mcqExercise,
          listenTapExercise,
          listenTypeExercise,
          speakExercise,
        ],
      );
      when(() => repository.getLessonContent('es_en.u1.l1'))
          .thenAnswer((_) async => Ok(full));

      final result = await useCase('es_en.u1.l1');

      expect(
        result,
        isA<Ok<LessonContent>>().having(
          (ok) => ok.value.exercises,
          'exercises',
          [mcqExercise],
        ),
      );
    },
  );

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

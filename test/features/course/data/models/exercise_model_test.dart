import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/exercise_model.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';

void main() {
  final cases = <({String type, Map<String, Object?> json, Matcher entity})>[
    (
      type: 'mcq_image',
      json: {
        'id': 'x.e01',
        'type': 'mcq_image',
        'prompt': 'Which one is “the man”?',
        'options': [
          {'text': 'el hombre', 'imageKey': 'man'},
          {'text': 'la mujer', 'imageKey': 'woman'},
          {'text': 'el niño', 'imageKey': 'boy'},
        ],
        'answer': 'el hombre',
      },
      entity: isA<McqImageExercise>()
          .having((e) => e.options.first.picture, 'picture', PictureKey.man)
          .having((e) => e.answer, 'answer', 'el hombre'),
    ),
    (
      type: 'word_bank',
      json: {
        'id': 'x.e01',
        'type': 'word_bank',
        'prompt': 'Thank you.',
        'answer': 'Gracias.',
        'acceptedAnswers': ['Muchas gracias.'],
        'tiles': ['gracias', 'por'],
      },
      entity: isA<WordBankExercise>().having(
        (e) => e.acceptedAnswers,
        'accepted',
        ['Muchas gracias.'],
      ),
    ),
    (
      type: 'type_translate',
      json: {
        'id': 'x.e01',
        'type': 'type_translate',
        'prompt': 'I am Ana.',
        'answer': 'Soy Ana.',
      },
      entity: isA<TypeTranslateExercise>().having(
        (e) => e.acceptedAnswers,
        'defaults to empty',
        isEmpty,
      ),
    ),
    (
      type: 'match_pairs',
      json: {
        'id': 'x.e01',
        'type': 'match_pairs',
        'pairs': [
          {'target': 'Hola', 'native': 'Hello'},
        ],
      },
      entity: isA<MatchPairsExercise>().having(
        (e) => e.pairs.single.native,
        'native',
        'Hello',
      ),
    ),
    (
      type: 'listen_tap',
      json: {
        'id': 'x.e01',
        'type': 'listen_tap',
        'answer': 'Hola.',
        'tiles': ['hola', 'adiós'],
      },
      entity: isA<ListenTapExercise>(),
    ),
    (
      type: 'listen_type',
      json: {'id': 'x.e01', 'type': 'listen_type', 'answer': 'Hola.'},
      entity: isA<ListenTypeExercise>(),
    ),
    (
      type: 'fill_blank',
      json: {
        'id': 'x.e01',
        'type': 'fill_blank',
        'prompt': '___ días',
        'translation': 'Good morning',
        'options': ['Buenos', 'Buenas', 'Bueno'],
        'answer': 'Buenos',
      },
      entity: isA<FillBlankExercise>(),
    ),
    (
      type: 'speak',
      json: {
        'id': 'x.e01',
        'type': 'speak',
        'answer': 'Hola.',
        'translation': 'Hello.',
      },
      entity: isA<SpeakExercise>(),
    ),
  ];

  for (final c in cases) {
    test('${c.type}: parses and round-trips through a database row', () {
      final model = ExerciseModel.fromJson(c.json, lessonId: 'x', position: 3);
      expect(model.toEntity(), c.entity);
      expect(model.position, 3);

      final row = model.toMap();
      expect(row['type'], c.type);
      expect(row['lesson_id'], 'x');
      final restored = ExerciseModel.fromMap(row);
      expect(restored, model);
      expect(restored.toEntity(), model.toEntity());
    });
  }

  test('unknown type throws CacheException', () {
    expect(
      () => ExerciseModel.fromJson(
        {'id': 'x.e01', 'type': 'dance', 'answer': 'x'},
        lessonId: 'x',
        position: 0,
      ),
      throwsA(isA<CacheException>()),
    );
  });

  test('missing field throws CacheException', () {
    expect(
      () => ExerciseModel.fromJson(
        {'id': 'x.e01', 'type': 'speak', 'answer': 'Hola.'},
        lessonId: 'x',
        position: 0,
      ),
      throwsA(isA<CacheException>()),
    );
  });

  test('wrong typed field throws CacheException', () {
    expect(
      () => ExerciseModel.fromJson(
        {'id': 'x.e01', 'type': 'listen_tap', 'answer': 'Hola.', 'tiles': 'x'},
        lessonId: 'x',
        position: 0,
      ),
      throwsA(isA<CacheException>()),
    );
  });

  test('unknown imageKey throws CacheException', () {
    expect(
      () => ExerciseModel.fromJson(
        {
          'id': 'x.e01',
          'type': 'mcq_image',
          'prompt': 'p',
          'options': [
            {'text': 'a', 'imageKey': 'unicorn'},
          ],
          'answer': 'a',
        },
        lessonId: 'x',
        position: 0,
      ),
      throwsA(isA<CacheException>()),
    );
  });

  test('a malformed row throws CacheException', () {
    expect(
      () => ExerciseModel.fromMap(const {'id': 'x', 'data': 'not json'}),
      throwsA(isA<CacheException>()),
    );
  });
}

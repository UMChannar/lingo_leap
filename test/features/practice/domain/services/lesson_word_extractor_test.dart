import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/practice/domain/services/lesson_word_extractor.dart';

import '../../../lesson/lesson_fixtures.dart';

void main() {
  const extractor = LessonWordExtractor();

  test('extracts deduplicated target/native pairs across exercise types', () {
    final words = extractor.extract([
      matchPairsExercise,
      wordBankExercise,
      fillBlankExercise,
      speakExercise,
      typeTranslateExercise,
    ]);

    expect(
      words.map((w) => w.target),
      containsAll([
        'Hola',
        'Adiós',
        'Gracias',
        'Buenos días, Ana.',
        '¡Buenos días!',
        'Buenos días.',
        'Hola, ¿qué tal?',
      ]),
    );
    expect(words.length, 7);
  });
}

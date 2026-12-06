import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';

void main() {
  const checker = AnswerChecker();

  group('normalize', () {
    final cases = <(String, String)>[
      ('¡Hola! Buenas tardes.', 'hola buenas tardes'),
      ('Buenos días, Ana.', 'buenos dias ana'),
      ('¿Cómo estás?', 'como estas'),
      ('  hola   mundo  ', 'hola mundo'),
      ("Hi, how's it going?", 'hi hows it going'),
      ('   ', ''),
    ];

    for (final (input, expected) in cases) {
      test('normalizes "$input" -> "$expected"', () {
        expect(checker.normalize(input), expected);
      });
    }
  });

  group('levenshtein', () {
    final cases = <(String, String, int)>[
      ('hola', 'hola', 0),
      ('', '', 0),
      ('hola', '', 4),
      ('', 'hola', 4),
      ('hola', 'hols', 1),
      ('hola', 'hol', 1),
      ('hola', 'holaa', 1),
      ('hola', 'adios', 5),
    ];

    for (final (a, b, dist) in cases) {
      test('distance("$a", "$b") == $dist', () {
        expect(checker.levenshtein(a, b), dist);
      });
    }
  });

  group('check', () {
    final cases =
        <
          (
            String description,
            String input,
            String expected,
            List<String> accepted,
            AnswerResult want,
          )
        >[
          (
            'exact match',
            'Buenos días, Ana.',
            'Buenos días, Ana.',
            const [],
            const AnswerResult(
              correct: true,
              typo: false,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'ignores case, accents, punctuation and extra spaces',
            '  buenos   dias ana ',
            'Buenos días, Ana.',
            const [],
            const AnswerResult(
              correct: true,
              typo: false,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'matches accepted alternate answer',
            'Ana buenos dias',
            'Buenos días, Ana.',
            const ['Buen día, Ana.', 'Ana, buenos días.'],
            const AnswerResult(
              correct: true,
              typo: false,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'accepts single character typo on expected answer',
            'buenos dia Ana',
            'Buenos días, Ana.',
            const [],
            const AnswerResult(
              correct: true,
              typo: true,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'accepts single character typo on accepted variant',
            'buen dia An',
            'Buenos días, Ana.',
            const ['Buen día, Ana.'],
            const AnswerResult(
              correct: true,
              typo: true,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'rejects two character difference',
            'bueno dia Ana',
            'Buenos días, Ana.',
            const [],
            const AnswerResult(
              correct: false,
              typo: false,
              expected: 'Buenos días, Ana.',
            ),
          ),
          (
            'does not allow typo tolerance on very short words (< 3 chars)',
            'yo',
            'no',
            const [],
            const AnswerResult(correct: false, typo: false, expected: 'no'),
          ),
          (
            'rejects empty or punctuation-only input',
            '   ?! ',
            'Hola',
            const [],
            const AnswerResult(correct: false, typo: false, expected: 'Hola'),
          ),
        ];

    for (final (desc, input, expected, accepted, want) in cases) {
      test(desc, () {
        expect(
          checker.check(
            input: input,
            expected: expected,
            acceptedAnswers: accepted,
          ),
          want,
        );
      });
    }
  });

  group('checkSpeech', () {
    final cases =
        <(String description, String transcript, String expected, bool ok)>[
          ('exact match', 'Buenos días.', 'Buenos días.', true),
          (
            'ignores accents and punctuation',
            'buenos dias',
            'Buenos días.',
            true,
          ),
          (
            'accepts minor recognition drift >= 75%',
            'bueno dias',
            'Buenos días.',
            true,
          ),
          (
            'rejects unrelated transcript',
            'hasta luego',
            'Buenos días.',
            false,
          ),
          ('rejects empty transcript', '   ', 'Buenos días.', false),
        ];

    for (final (desc, transcript, expected, ok) in cases) {
      test(desc, () {
        expect(
          checker.checkSpeech(transcript: transcript, expected: expected),
          AnswerResult(correct: ok, typo: false, expected: expected),
        );
      });
    }
  });
}

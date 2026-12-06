import 'package:diacritic/diacritic.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';

class AnswerChecker {
  const AnswerChecker();

  static final RegExp _punctuation = RegExp(r'''[¿¡?!.,;:"'’‘“”()—–\-]''');
  static final RegExp _whitespace = RegExp(r'\s+');
  static const int _minLengthForTypo = 3;

  String normalize(String text) {
    final withoutDiacritics = removeDiacritics(text).toLowerCase();
    final withoutPunctuation = withoutDiacritics.replaceAll(_punctuation, '');
    return withoutPunctuation.replaceAll(_whitespace, ' ').trim();
  }

  AnswerResult check({
    required String input,
    required String expected,
    List<String> acceptedAnswers = const [],
  }) {
    final normalizedInput = normalize(input);
    if (normalizedInput.isEmpty) {
      return AnswerResult(correct: false, typo: false, expected: expected);
    }

    final candidates = [expected, ...acceptedAnswers];
    final normalizedCandidates = [
      for (final candidate in candidates) normalize(candidate),
    ];

    for (final candidate in normalizedCandidates) {
      if (normalizedInput == candidate) {
        return AnswerResult(correct: true, typo: false, expected: expected);
      }
    }

    for (final candidate in normalizedCandidates) {
      if (candidate.length >= _minLengthForTypo &&
          levenshtein(normalizedInput, candidate) <= 1) {
        return AnswerResult(correct: true, typo: true, expected: expected);
      }
    }

    return AnswerResult(correct: false, typo: false, expected: expected);
  }

  AnswerResult checkSpeech({
    required String transcript,
    required String expected,
    double similarityThreshold = 0.75,
  }) {
    final normalizedInput = normalize(transcript);
    final normalizedExpected = normalize(expected);
    if (normalizedInput.isEmpty || normalizedExpected.isEmpty) {
      return AnswerResult(correct: false, typo: false, expected: expected);
    }

    if (normalizedInput == normalizedExpected) {
      return AnswerResult(correct: true, typo: false, expected: expected);
    }

    final distance = levenshtein(normalizedInput, normalizedExpected);
    final maxLength = normalizedInput.length > normalizedExpected.length
        ? normalizedInput.length
        : normalizedExpected.length;
    final similarity = 1.0 - (distance / maxLength);

    return AnswerResult(
      correct: similarity >= similarityThreshold,
      typo: false,
      expected: expected,
    );
  }

  int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final aUnits = a.codeUnits;
    final bUnits = b.codeUnits;
    var previous = List<int>.generate(bUnits.length + 1, (i) => i);
    var current = List<int>.filled(bUnits.length + 1, 0);

    for (var i = 1; i <= aUnits.length; i++) {
      current[0] = i;
      for (var j = 1; j <= bUnits.length; j++) {
        final cost = aUnits[i - 1] == bUnits[j - 1] ? 0 : 1;
        final deletion = previous[j] + 1;
        final insertion = current[j - 1] + 1;
        final substitution = previous[j - 1] + cost;
        var minCost = deletion < insertion ? deletion : insertion;
        if (substitution < minCost) minCost = substitution;
        current[j] = minCost;
      }
      final swap = previous;
      previous = current;
      current = swap;
    }

    return previous[bUnits.length];
  }
}

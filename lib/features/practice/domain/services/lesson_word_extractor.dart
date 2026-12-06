import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';

class LessonWordExtractor {
  const LessonWordExtractor();

  List<PracticeWordInput> extract(List<Exercise> exercises) {
    final seen = <String>{};
    final result = <PracticeWordInput>[];

    void add(String target, String native) {
      final t = target.trim();
      final n = native.trim();
      if (t.isEmpty || n.isEmpty) return;
      final key = t.toLowerCase();
      if (seen.add(key)) {
        result.add(PracticeWordInput(target: t, native: n));
      }
    }

    for (final exercise in exercises) {
      switch (exercise) {
        case MatchPairsExercise(:final pairs):
          for (final pair in pairs) {
            add(pair.target, pair.native);
          }
        case SpeakExercise(:final answer, :final translation):
          add(answer, translation);
        case WordBankExercise(:final answer, :final prompt):
          add(answer, prompt);
        case TypeTranslateExercise(:final answer, :final prompt):
          add(answer, prompt);
        case FillBlankExercise(
          :final prompt,
          :final answer,
          :final translation,
        ):
          add(prompt.replaceAll('___', answer), translation);
        case McqImageExercise() || ListenTapExercise() || ListenTypeExercise():
          break;
      }
    }

    return List.unmodifiable(result);
  }
}

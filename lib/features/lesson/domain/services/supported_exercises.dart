import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

/// Returns whether the lesson player supports [exercise].
/// All 8 exercise subtypes are supported as of Milestone 4.
bool isExerciseSupported(Exercise exercise) {
  return switch (exercise) {
    McqImageExercise() ||
    WordBankExercise() ||
    TypeTranslateExercise() ||
    MatchPairsExercise() ||
    ListenTapExercise() ||
    ListenTypeExercise() ||
    FillBlankExercise() ||
    SpeakExercise() => true,
  };
}

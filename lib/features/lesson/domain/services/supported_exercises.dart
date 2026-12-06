import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

/// Filters exercises to the subtypes supported by the current lesson player.
/// Milestone 4 expands this as type, fill-blank, listen and speak widgets land.
bool isExerciseSupported(Exercise exercise) {
  return switch (exercise) {
    McqImageExercise() || WordBankExercise() || MatchPairsExercise() => true,
    TypeTranslateExercise() ||
    ListenTapExercise() ||
    ListenTypeExercise() ||
    FillBlankExercise() ||
    SpeakExercise() => false,
  };
}

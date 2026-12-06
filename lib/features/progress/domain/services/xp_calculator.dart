import 'package:lingo_leap/features/progress/domain/entities/lesson_xp_breakdown.dart';

class XpCalculator {
  const XpCalculator();

  static const int xpPerExercise = 2;
  static const int lessonCompletionBonus = 10;
  static const int checkpointCompletionBonus = 20;
  static const int perfectLessonBonus = 5;
  static const int comboMediumBonus = 2;
  static const int comboHighBonus = 5;
  static const int lessonBaseGems = 5;
  static const int checkpointBaseGems = 15;
  static const int perfectLessonGems = 5;

  LessonXpBreakdown calculate({
    required int exercisesCompleted,
    required int mistakes,
    required int maxCombo,
    required bool isCheckpoint,
  }) {
    final safeExercises = exercisesCompleted < 0 ? 0 : exercisesCompleted;
    final exerciseXp = safeExercises * xpPerExercise;
    final completionBonus = safeExercises == 0
        ? 0
        : (isCheckpoint ? checkpointCompletionBonus : lessonCompletionBonus);
    final isPerfect = safeExercises > 0 && mistakes == 0;
    final perfectBonus = isPerfect ? perfectLessonBonus : 0;
    final comboBonus = maxCombo >= 5
        ? comboHighBonus
        : (maxCombo >= 3 ? comboMediumBonus : 0);
    final gemsEarned = safeExercises == 0
        ? 0
        : (isCheckpoint ? checkpointBaseGems : lessonBaseGems) +
              (isPerfect ? perfectLessonGems : 0);

    return LessonXpBreakdown(
      exerciseXp: exerciseXp,
      completionBonus: completionBonus,
      perfectBonus: perfectBonus,
      comboBonus: comboBonus,
      gemsEarned: gemsEarned,
    );
  }
}

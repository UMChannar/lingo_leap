import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_xp_breakdown.dart';
import 'package:lingo_leap/features/progress/domain/services/xp_calculator.dart';

void main() {
  const calculator = XpCalculator();

  final cases =
      <
        (
          String name,
          int exercises,
          int mistakes,
          int maxCombo,
          bool checkpoint,
          LessonXpBreakdown want,
        )
      >[
        (
          'perfect standard lesson with high combo',
          10,
          0,
          10,
          false,
          const LessonXpBreakdown(
            exerciseXp: 20,
            completionBonus: 10,
            perfectBonus: 5,
            comboBonus: 5,
            gemsEarned: 10,
          ),
        ),
        (
          'standard lesson with mistakes and medium combo',
          10,
          2,
          4,
          false,
          const LessonXpBreakdown(
            exerciseXp: 20,
            completionBonus: 10,
            perfectBonus: 0,
            comboBonus: 2,
            gemsEarned: 5,
          ),
        ),
        (
          'perfect checkpoint awards checkpoint bonus and gems',
          10,
          0,
          6,
          true,
          const LessonXpBreakdown(
            exerciseXp: 20,
            completionBonus: 20,
            perfectBonus: 5,
            comboBonus: 5,
            gemsEarned: 20,
          ),
        ),
        (
          'low combo awards no combo bonus',
          5,
          1,
          2,
          false,
          const LessonXpBreakdown(
            exerciseXp: 10,
            completionBonus: 10,
            perfectBonus: 0,
            comboBonus: 0,
            gemsEarned: 5,
          ),
        ),
        (
          'zero exercises yields zero XP and gems',
          0,
          0,
          0,
          false,
          const LessonXpBreakdown(
            exerciseXp: 0,
            completionBonus: 0,
            perfectBonus: 0,
            comboBonus: 0,
            gemsEarned: 0,
          ),
        ),
      ];

  for (final (name, exercises, mistakes, maxCombo, checkpoint, want) in cases) {
    test(name, () {
      expect(
        calculator.calculate(
          exercisesCompleted: exercises,
          mistakes: mistakes,
          maxCombo: maxCombo,
          isCheckpoint: checkpoint,
        ),
        want,
      );
    });
  }
}

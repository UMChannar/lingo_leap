import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';

void main() {
  const table = <(DailyGoal, int, int)>[
    (DailyGoal.casual, 5, 10),
    (DailyGoal.regular, 10, 20),
    (DailyGoal.serious, 15, 30),
    (DailyGoal.intense, 20, 40),
  ];

  for (final (goal, minutes, xp) in table) {
    test('$goal is $minutes min and $xp XP', () {
      expect(goal.minutes, minutes);
      expect(goal.xpTarget, xp);
    });
  }
}

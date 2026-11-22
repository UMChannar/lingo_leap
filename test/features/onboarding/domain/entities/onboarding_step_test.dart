import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/onboarding_step.dart';

void main() {
  const table =
      <(OnboardingStep, int, double, OnboardingStep?, OnboardingStep?)>[
        (OnboardingStep.language, 1, 0.2, OnboardingStep.reason, null),
        (
          OnboardingStep.reason,
          2,
          0.4,
          OnboardingStep.level,
          OnboardingStep.language,
        ),
        (
          OnboardingStep.level,
          3,
          0.6,
          OnboardingStep.dailyGoal,
          OnboardingStep.reason,
        ),
        (
          OnboardingStep.dailyGoal,
          4,
          0.8,
          OnboardingStep.reminder,
          OnboardingStep.level,
        ),
        (OnboardingStep.reminder, 5, 1.0, null, OnboardingStep.dailyGoal),
      ];

  for (final (step, number, progress, next, previous) in table) {
    test('$step is step $number', () {
      expect(step.number, number);
      expect(step.progress, closeTo(progress, 1e-9));
      expect(step.next, next);
      expect(step.previous, previous);
      expect(step.isFirst, number == 1);
      expect(step.isLast, number == 5);
    });
  }

  test('total is 5', () => expect(OnboardingStep.total, 5));
}

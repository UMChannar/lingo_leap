enum OnboardingStep {
  language,
  reason,
  level,
  dailyGoal,
  reminder;

  static int get total => values.length;

  int get number => index + 1;

  double get progress => number / total;

  bool get isFirst => this == values.first;

  bool get isLast => this == values.last;

  OnboardingStep? get next => isLast ? null : values[index + 1];

  OnboardingStep? get previous => isFirst ? null : values[index - 1];
}

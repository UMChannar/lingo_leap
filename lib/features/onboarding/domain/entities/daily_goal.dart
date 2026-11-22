enum DailyGoal {
  casual(minutes: 5, xpTarget: 10),
  regular(minutes: 10, xpTarget: 20),
  serious(minutes: 15, xpTarget: 30),
  intense(minutes: 20, xpTarget: 40);

  const DailyGoal({required this.minutes, required this.xpTarget});

  final int minutes;
  final int xpTarget;
}

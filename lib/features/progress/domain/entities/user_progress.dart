import 'package:equatable/equatable.dart';

class UserProgress extends Equatable {
  const UserProgress({
    required this.totalXp,
    required this.dailyGoalXp,
    required this.todayXp,
    required this.gems,
    required this.hearts,
    required this.heartsLastRegenAt,
    required this.streakCurrent,
    required this.streakLongest,
    required this.streakLastActiveDate,
    required this.streakFreezes,
    this.activeDates = const {},
  });

  final int totalXp;
  final int dailyGoalXp;
  final int todayXp;
  final int gems;
  final int hearts;
  final DateTime? heartsLastRegenAt;
  final int streakCurrent;
  final int streakLongest;
  final String? streakLastActiveDate;
  final int streakFreezes;
  final Set<String> activeDates;

  double get dailyGoalProgress {
    if (dailyGoalXp <= 0) return 1.0;
    return (todayXp / dailyGoalXp).clamp(0.0, 1.0);
  }

  bool get isDailyGoalMet => dailyGoalXp > 0 && todayXp >= dailyGoalXp;

  @override
  List<Object?> get props => [
    totalXp,
    dailyGoalXp,
    todayXp,
    gems,
    hearts,
    heartsLastRegenAt,
    streakCurrent,
    streakLongest,
    streakLastActiveDate,
    streakFreezes,
    activeDates,
  ];
}

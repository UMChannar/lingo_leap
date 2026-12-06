import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_xp_breakdown.dart';

class LessonRewardResult extends Equatable {
  const LessonRewardResult({
    required this.xpBreakdown,
    required this.dailyGoalMetNow,
    required this.streakAfter,
    required this.todayXpAfter,
    required this.dailyGoalXp,
  });

  final LessonXpBreakdown xpBreakdown;
  final bool dailyGoalMetNow;
  final int streakAfter;
  final int todayXpAfter;
  final int dailyGoalXp;

  double get dailyGoalProgress {
    if (dailyGoalXp <= 0) return 1.0;
    return (todayXpAfter / dailyGoalXp).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
    xpBreakdown,
    dailyGoalMetNow,
    streakAfter,
    todayXpAfter,
    dailyGoalXp,
  ];
}

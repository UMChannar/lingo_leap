import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/profile/domain/entities/achievement_progress.dart';

class DailyXpPoint extends Equatable {
  const DailyXpPoint({
    required this.dateKey,
    required this.weekday,
    required this.xp,
  });

  final String dateKey;
  final int weekday;
  final int xp;

  @override
  List<Object?> get props => [dateKey, weekday, xp];
}

class ProfileSummary extends Equatable {
  const ProfileSummary({
    required this.joinedAt,
    required this.courseId,
    required this.totalXp,
    required this.streakCurrent,
    required this.streakLongest,
    required this.gems,
    required this.lessonsCompleted,
    required this.wordsLearned,
    required this.leagueTier,
    required this.last7DaysXp,
    required this.achievements,
  });

  final DateTime joinedAt;
  final String courseId;
  final int totalXp;
  final int streakCurrent;
  final int streakLongest;
  final int gems;
  final int lessonsCompleted;
  final int wordsLearned;
  final LeagueTier leagueTier;
  final List<DailyXpPoint> last7DaysXp;
  final List<AchievementProgress> achievements;

  @override
  List<Object?> get props => [
    joinedAt,
    courseId,
    totalXp,
    streakCurrent,
    streakLongest,
    gems,
    lessonsCompleted,
    wordsLearned,
    leagueTier,
    last7DaysXp,
    achievements,
  ];
}

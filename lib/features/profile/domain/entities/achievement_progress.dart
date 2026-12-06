import 'package:equatable/equatable.dart';

enum AchievementId {
  firstLesson,
  streak7,
  xp1000,
  lessons5,
  words20,
  unitMaster,
}

class AchievementProgress extends Equatable {
  const AchievementProgress({
    required this.id,
    required this.current,
    required this.target,
  });

  final AchievementId id;
  final int current;
  final int target;

  bool get unlocked => current >= target;

  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [id, current, target];
}

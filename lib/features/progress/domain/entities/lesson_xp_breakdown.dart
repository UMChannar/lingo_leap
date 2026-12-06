import 'package:equatable/equatable.dart';

class LessonXpBreakdown extends Equatable {
  const LessonXpBreakdown({
    required this.exerciseXp,
    required this.completionBonus,
    required this.perfectBonus,
    required this.comboBonus,
    required this.gemsEarned,
  });

  final int exerciseXp;
  final int completionBonus;
  final int perfectBonus;
  final int comboBonus;
  final int gemsEarned;

  int get totalXp => exerciseXp + completionBonus + perfectBonus + comboBonus;

  @override
  List<Object?> get props => [
    exerciseXp,
    completionBonus,
    perfectBonus,
    comboBonus,
    gemsEarned,
  ];
}

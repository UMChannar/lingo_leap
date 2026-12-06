import 'package:equatable/equatable.dart';

class RecordLessonRewardParams extends Equatable {
  const RecordLessonRewardParams({
    required this.exercisesCompleted,
    required this.mistakes,
    required this.maxCombo,
    required this.isCheckpoint,
  });

  final int exercisesCompleted;
  final int mistakes;
  final int maxCombo;
  final bool isCheckpoint;

  @override
  List<Object?> get props => [
    exercisesCompleted,
    mistakes,
    maxCombo,
    isCheckpoint,
  ];
}

import 'package:equatable/equatable.dart';

class LessonProgress extends Equatable {
  const LessonProgress({
    required this.lessonId,
    required this.startedAt,
    required this.completedAt,
    required this.timesCompleted,
  });

  final String lessonId;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int timesCompleted;

  bool get isCompleted => completedAt != null;

  @override
  List<Object?> get props => [lessonId, startedAt, completedAt, timesCompleted];
}

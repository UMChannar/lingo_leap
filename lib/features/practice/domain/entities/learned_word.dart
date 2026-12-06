import 'package:equatable/equatable.dart';

class LearnedWord extends Equatable {
  const LearnedWord({
    required this.id,
    required this.courseId,
    required this.target,
    required this.native,
    required this.strength,
    required this.ease,
    required this.intervalDays,
    required this.repetitions,
    required this.dueAt,
  });

  final String id;
  final String courseId;
  final String target;
  final String native;
  final double strength;
  final double ease;
  final int intervalDays;
  final int repetitions;
  final DateTime dueAt;

  bool isDueAt(DateTime now) => !dueAt.isAfter(now);

  @override
  List<Object?> get props => [
    id,
    courseId,
    target,
    native,
    strength,
    ease,
    intervalDays,
    repetitions,
    dueAt,
  ];
}

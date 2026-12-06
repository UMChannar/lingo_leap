import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';

class LearnedWordModel {
  const LearnedWordModel({
    required this.id,
    required this.courseId,
    required this.target,
    required this.native,
    required this.strength,
    required this.ease,
    required this.intervalDays,
    required this.repetitions,
    required this.dueAtMs,
    required this.updatedAtMs,
  });

  factory LearnedWordModel.fromMap(Map<String, Object?> map) {
    return LearnedWordModel(
      id: map['id']! as String,
      courseId: map['course_id']! as String,
      target: map['target']! as String,
      native: map['native']! as String,
      strength: (map['strength']! as num).toDouble(),
      ease: (map['ease']! as num).toDouble(),
      intervalDays: map['interval_days']! as int,
      repetitions: map['repetitions']! as int,
      dueAtMs: map['due_at']! as int,
      updatedAtMs: map['updated_at']! as int,
    );
  }

  final String id;
  final String courseId;
  final String target;
  final String native;
  final double strength;
  final double ease;
  final int intervalDays;
  final int repetitions;
  final int dueAtMs;
  final int updatedAtMs;

  LearnedWord toEntity() => LearnedWord(
    id: id,
    courseId: courseId,
    target: target,
    native: native,
    strength: strength,
    ease: ease,
    intervalDays: intervalDays,
    repetitions: repetitions,
    dueAt: DateTime.fromMillisecondsSinceEpoch(dueAtMs, isUtc: true),
  );
}

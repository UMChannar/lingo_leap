import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_progress.dart';

class LessonProgressModel extends Equatable {
  const LessonProgressModel({
    required this.lessonId,
    required this.startedAtMs,
    required this.completedAtMs,
    required this.timesCompleted,
  });

  factory LessonProgressModel.fromMap(Map<String, Object?> map) {
    try {
      return LessonProgressModel(
        lessonId: map['lesson_id']! as String,
        startedAtMs: map['started_at'] as int?,
        completedAtMs: map['completed_at'] as int?,
        timesCompleted: map['times_completed']! as int,
      );
    } on Object {
      throw const CacheException('Malformed lesson progress row');
    }
  }

  final String lessonId;
  final int? startedAtMs;
  final int? completedAtMs;
  final int timesCompleted;

  static DateTime? _utc(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  LessonProgress toEntity() => LessonProgress(
    lessonId: lessonId,
    startedAt: _utc(startedAtMs),
    completedAt: _utc(completedAtMs),
    timesCompleted: timesCompleted,
  );

  @override
  List<Object?> get props => [
    lessonId,
    startedAtMs,
    completedAtMs,
    timesCompleted,
  ];
}

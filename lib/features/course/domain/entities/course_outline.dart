import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_unit.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_progress.dart';

class CourseOutline extends Equatable {
  const CourseOutline({
    required this.courseId,
    required this.units,
    required this.progress,
  });

  final String courseId;
  final List<CourseUnit> units;

  /// Progress rows keyed by lesson id.
  final Map<String, LessonProgress> progress;

  @override
  List<Object?> get props => [courseId, units, progress];
}

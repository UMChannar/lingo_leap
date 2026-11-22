import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';

class CourseLesson extends Equatable {
  const CourseLesson({
    required this.id,
    required this.unitId,
    required this.position,
    required this.kind,
    required this.title,
  });

  final String id;
  final String unitId;
  final int position;
  final LessonKind kind;
  final String title;

  @override
  List<Object?> get props => [id, unitId, position, kind, title];
}

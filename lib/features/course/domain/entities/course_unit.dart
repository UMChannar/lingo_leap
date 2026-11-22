import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';

class CourseUnit extends Equatable {
  const CourseUnit({
    required this.id,
    required this.position,
    required this.title,
    required this.description,
    required this.color,
    required this.lessons,
  });

  final String id;
  final int position;
  final String title;
  final String description;
  final UnitColor color;
  final List<CourseLesson> lessons;

  @override
  List<Object?> get props => [id, position, title, description, color, lessons];
}

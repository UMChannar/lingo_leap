import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

class LessonContent extends Equatable {
  const LessonContent({
    required this.courseId,
    required this.unitTitle,
    required this.lesson,
    required this.exercises,
  });

  final String courseId;
  final String unitTitle;
  final CourseLesson lesson;
  final List<Exercise> exercises;

  LessonContent copyWith({List<Exercise>? exercises}) {
    return LessonContent(
      courseId: courseId,
      unitTitle: unitTitle,
      lesson: lesson,
      exercises: exercises ?? this.exercises,
    );
  }

  @override
  List<Object?> get props => [courseId, unitTitle, lesson, exercises];
}

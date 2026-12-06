import 'package:equatable/equatable.dart';

class LessonProgressParams extends Equatable {
  const LessonProgressParams({required this.lessonId, required this.courseId});

  final String lessonId;
  final String courseId;

  @override
  List<Object?> get props => [lessonId, courseId];
}

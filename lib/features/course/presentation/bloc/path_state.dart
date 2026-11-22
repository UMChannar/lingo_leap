import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';

enum PathStatus { initial, loading, success, empty, failure }

final class PathState extends Equatable {
  const PathState({
    this.status = PathStatus.initial,
    this.course,
    this.path,
    this.failure,
  });

  final PathStatus status;
  final CourseLanguage? course;
  final LearningPath? path;
  final Failure? failure;

  PathState copyWith({
    PathStatus? status,
    CourseLanguage? course,
    LearningPath? path,
    Failure? failure,
  }) {
    return PathState(
      status: status ?? this.status,
      course: course ?? this.course,
      path: path ?? this.path,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, course, path, failure];
}

import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';

class PathNode extends Equatable {
  const PathNode({
    required this.lesson,
    required this.state,
    required this.isStarted,
  });

  final CourseLesson lesson;
  final NodeState state;

  /// True for the current node when the learner already opened it before.
  final bool isStarted;

  @override
  List<Object?> get props => [lesson, state, isStarted];
}

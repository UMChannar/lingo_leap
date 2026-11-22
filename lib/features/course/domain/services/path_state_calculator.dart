import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';
import 'package:lingo_leap/features/course/domain/entities/path_unit.dart';

class PathStateCalculator {
  const PathStateCalculator();

  LearningPath build(CourseOutline outline) {
    bool isDone(CourseLesson lesson) =>
        outline.progress[lesson.id]?.isCompleted ?? false;

    String? currentId;
    for (final unit in outline.units) {
      for (final lesson in unit.lessons) {
        if (!isDone(lesson)) {
          currentId = lesson.id;
          break;
        }
      }
      if (currentId != null) break;
    }

    final units = [
      for (final unit in outline.units)
        PathUnit(
          unit: unit,
          nodes: [
            for (final lesson in unit.lessons)
              PathNode(
                lesson: lesson,
                state: isDone(lesson)
                    ? NodeState.completed
                    : lesson.id == currentId
                    ? NodeState.current
                    : NodeState.locked,
                isStarted:
                    lesson.id == currentId &&
                    outline.progress[lesson.id]?.startedAt != null,
              ),
          ],
        ),
    ];
    return LearningPath(
      courseId: outline.courseId,
      units: units,
      currentLessonId: currentId,
    );
  }
}

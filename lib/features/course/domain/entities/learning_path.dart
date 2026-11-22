import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/path_unit.dart';

class LearningPath extends Equatable {
  const LearningPath({
    required this.courseId,
    required this.units,
    required this.currentLessonId,
  });

  final String courseId;
  final List<PathUnit> units;
  final String? currentLessonId;

  bool get isEmpty => units.every((u) => u.nodes.isEmpty);

  @override
  List<Object?> get props => [courseId, units, currentLessonId];
}

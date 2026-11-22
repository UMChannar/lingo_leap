import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/course_unit.dart';
import 'package:lingo_leap/features/course/domain/entities/path_node.dart';

class PathUnit extends Equatable {
  const PathUnit({required this.unit, required this.nodes});

  final CourseUnit unit;
  final List<PathNode> nodes;

  @override
  List<Object?> get props => [unit, nodes];
}

import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/exercise_model.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';

class LessonModel extends Equatable {
  const LessonModel({
    required this.id,
    required this.unitId,
    required this.position,
    required this.kind,
    required this.title,
    this.exercises = const [],
  });

  factory LessonModel.fromJson(
    Map<String, Object?> json, {
    required String unitId,
    required int position,
  }) {
    final id = JsonFields.string(json, 'id');
    final exerciseJson = JsonFields.objects(json, 'exercises');
    if (exerciseJson.isEmpty) {
      throw const CacheException('Invalid course content: empty lesson');
    }
    return LessonModel(
      id: id,
      unitId: unitId,
      position: position,
      kind: JsonFields.enumValue(LessonKind.values, json, 'kind'),
      title: JsonFields.string(json, 'title'),
      exercises: [
        for (var i = 0; i < exerciseJson.length; i++)
          ExerciseModel.fromJson(exerciseJson[i], lessonId: id, position: i),
      ],
    );
  }

  factory LessonModel.fromMap(Map<String, Object?> map) {
    try {
      return LessonModel(
        id: map['id']! as String,
        unitId: map['unit_id']! as String,
        position: map['position']! as int,
        kind: LessonKind.values.byName(map['kind']! as String),
        title: map['title']! as String,
      );
    } on Object {
      throw const CacheException('Malformed lesson row');
    }
  }

  final String id;
  final String unitId;
  final int position;
  final LessonKind kind;
  final String title;
  final List<ExerciseModel> exercises;

  Map<String, Object?> toMap() => {
    'id': id,
    'unit_id': unitId,
    'position': position,
    'kind': kind.name,
    'title': title,
  };

  CourseLesson toEntity() => CourseLesson(
    id: id,
    unitId: unitId,
    position: position,
    kind: kind,
    title: title,
  );

  @override
  List<Object?> get props => [id, unitId, position, kind, title, exercises];
}

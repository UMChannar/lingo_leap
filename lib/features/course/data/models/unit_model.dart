import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/guidebook_model.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';
import 'package:lingo_leap/features/course/data/models/lesson_model.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/course_unit.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';

class UnitModel extends Equatable {
  const UnitModel({
    required this.id,
    required this.courseId,
    required this.position,
    required this.title,
    required this.description,
    required this.color,
    this.guidebook,
    this.lessons = const [],
  });

  factory UnitModel.fromJson(
    Map<String, Object?> json, {
    required String courseId,
    required int position,
  }) {
    final id = JsonFields.string(json, 'id');
    final lessonJson = JsonFields.objects(json, 'lessons');
    if (lessonJson.isEmpty) {
      throw const CacheException('Invalid course content: empty unit');
    }
    return UnitModel(
      id: id,
      courseId: courseId,
      position: position,
      title: JsonFields.string(json, 'title'),
      description: JsonFields.string(json, 'description'),
      color: JsonFields.enumValue(UnitColor.values, json, 'color'),
      guidebook: GuidebookModel.fromJson(JsonFields.object(json, 'guidebook')),
      lessons: [
        for (var i = 0; i < lessonJson.length; i++)
          LessonModel.fromJson(lessonJson[i], unitId: id, position: i),
      ],
    );
  }

  /// Reads a `units` row. The `guidebook` column is optional so outline
  /// queries can skip it.
  factory UnitModel.fromMap(Map<String, Object?> map) {
    try {
      final rawGuidebook = map['guidebook'] as String?;
      return UnitModel(
        id: map['id']! as String,
        courseId: map['course_id']! as String,
        position: map['position']! as int,
        title: map['title']! as String,
        description: map['description']! as String,
        color: UnitColor.values.byName(map['color']! as String),
        guidebook: rawGuidebook == null
            ? null
            : GuidebookModel.fromJson(
                jsonDecode(rawGuidebook) as Map<String, Object?>,
              ),
      );
    } on Object {
      throw const CacheException('Malformed unit row');
    }
  }

  final String id;
  final String courseId;
  final int position;
  final String title;
  final String description;
  final UnitColor color;
  final GuidebookModel? guidebook;
  final List<LessonModel> lessons;

  Map<String, Object?> toMap() {
    final book = guidebook;
    if (book == null) {
      throw const CacheException('Unit has no guidebook to store');
    }
    return {
      'id': id,
      'course_id': courseId,
      'position': position,
      'title': title,
      'description': description,
      'color': color.name,
      'guidebook': jsonEncode(book.toJson()),
    };
  }

  CourseUnit toEntity(List<CourseLesson> lessons) => CourseUnit(
    id: id,
    position: position,
    title: title,
    description: description,
    color: color,
    lessons: lessons,
  );

  UnitGuidebook toGuidebookEntity() {
    final book = guidebook;
    if (book == null) {
      throw const CacheException('Unit row has no guidebook');
    }
    return book.toEntity(
      unitId: id,
      unitNumber: position + 1,
      unitTitle: title,
      unitDescription: description,
      color: color,
    );
  }

  @override
  List<Object?> get props => [
    id,
    courseId,
    position,
    title,
    description,
    color,
    guidebook,
    lessons,
  ];
}

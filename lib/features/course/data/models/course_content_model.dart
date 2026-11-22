import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';
import 'package:lingo_leap/features/course/data/models/unit_model.dart';

class CourseContentModel extends Equatable {
  const CourseContentModel({
    required this.id,
    required this.from,
    required this.to,
    required this.contentVersion,
    required this.units,
  });

  factory CourseContentModel.fromJson(
    Map<String, Object?> json, {
    required String expectedCourseId,
  }) {
    final id = JsonFields.string(json, 'id');
    if (id != expectedCourseId) {
      throw const CacheException('Invalid course content: course id mismatch');
    }
    final version = JsonFields.integer(json, 'contentVersion');
    if (version < 1) {
      throw const CacheException('Invalid course content: contentVersion < 1');
    }
    final unitJson = JsonFields.objects(json, 'units');
    if (unitJson.isEmpty) {
      throw const CacheException('Invalid course content: no units');
    }
    return CourseContentModel(
      id: id,
      from: JsonFields.string(json, 'from'),
      to: JsonFields.string(json, 'to'),
      contentVersion: version,
      units: [
        for (var i = 0; i < unitJson.length; i++)
          UnitModel.fromJson(unitJson[i], courseId: id, position: i),
      ],
    );
  }

  final String id;

  /// Source (native) language code, e.g. `en`.
  final String from;

  /// Target language code being learned, e.g. `es`.
  final String to;
  final int contentVersion;
  final List<UnitModel> units;

  @override
  List<Object?> get props => [id, from, to, contentVersion, units];
}

import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';

abstract interface class CourseRepository {
  /// Returns true when content was imported, false when already up to date.
  Future<Result<bool>> seedCourseContent(String courseId);

  Stream<Result<CourseOutline>> watchCourseOutline(String courseId);

  Future<Result<UnitGuidebook>> getUnitGuidebook(String unitId);
}

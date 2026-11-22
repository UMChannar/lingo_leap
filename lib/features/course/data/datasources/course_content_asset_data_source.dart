import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';

class CourseContentAssetDataSource {
  const CourseContentAssetDataSource(this._bundle);

  final AssetBundle _bundle;

  Future<Map<String, Object?>> loadRaw(String courseId) async {
    try {
      final text = await _bundle.loadString(
        'assets/content/$courseId/course.json',
      );
      return jsonDecode(text) as Map<String, Object?>;
    } on Object {
      throw const CacheException('Could not load bundled course content');
    }
  }

  int readVersion(Map<String, Object?> raw) =>
      JsonFields.integer(raw, 'contentVersion');

  CourseContentModel parse(Map<String, Object?> raw, String courseId) =>
      CourseContentModel.fromJson(raw, expectedCourseId: courseId);
}

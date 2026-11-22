import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/features/course/data/datasources/course_content_asset_data_source.dart';
import 'package:lingo_leap/features/course/data/datasources/course_local_data_source.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';

class CourseRepositoryImpl implements CourseRepository {
  const CourseRepositoryImpl(this._assets, this._local);

  final CourseContentAssetDataSource _assets;
  final CourseLocalDataSource _local;

  @override
  Future<Result<bool>> seedCourseContent(String courseId) {
    return guard(() async {
      final raw = await _assets.loadRaw(courseId);
      final bundled = _assets.readVersion(raw);
      final stored = await _local.storedContentVersion(courseId);
      if (stored != null && stored >= bundled) {
        if (stored > bundled) {
          AppLogger.warning(
            'Stored content version $stored is newer than bundled $bundled',
          );
        }
        return false;
      }
      // Parse (full validation) before anything is deleted.
      final model = _assets.parse(raw, courseId);
      await _local.replaceContent(model);
      return true;
    }, cacheMessage: loadFailureMessage);
  }

  @override
  Stream<Result<CourseOutline>> watchCourseOutline(String courseId) {
    return guardStream(() => _local.watchOutline(courseId));
  }

  @override
  Future<Result<UnitGuidebook>> getUnitGuidebook(String unitId) {
    return guard(() async {
      final unit = await _local.getUnit(unitId);
      return unit.toGuidebookEntity();
    }, cacheMessage: loadFailureMessage);
  }
}

import 'dart:async';

import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/data/models/lesson_model.dart';
import 'package:lingo_leap/features/course/data/models/lesson_progress_model.dart';
import 'package:lingo_leap/features/course/data/models/unit_model.dart';
import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:sqflite/sqflite.dart';

class CourseLocalDataSource {
  const CourseLocalDataSource(this._db, this._notifier, this._clock);

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;

  static const Set<String> _watchedTables = {
    DbTables.units,
    DbTables.lessons,
    DbTables.lessonProgress,
  };

  Future<int?> storedContentVersion(String courseId) async {
    try {
      final rows = await _db.query(
        DbTables.contentMeta,
        columns: ['content_version'],
        where: 'course_id = ?',
        whereArgs: [courseId],
        limit: 1,
      );
      return rows.isEmpty ? null : rows.first['content_version']! as int;
    } on Object {
      throw const CacheException('Could not read content version');
    }
  }

  /// Replaces a course's content and its version in one transaction. Lesson
  /// progress is never touched.
  Future<void> replaceContent(CourseContentModel model) async {
    try {
      await _db.transaction((txn) async {
        await txn.delete(
          DbTables.units,
          where: 'course_id = ?',
          whereArgs: [model.id],
        );
        final batch = txn.batch();
        for (final unit in model.units) {
          batch.insert(DbTables.units, unit.toMap());
          for (final lesson in unit.lessons) {
            batch.insert(DbTables.lessons, lesson.toMap());
            for (final exercise in lesson.exercises) {
              batch.insert(DbTables.exercises, exercise.toMap());
            }
          }
        }
        await batch.commit(noResult: true);
        await txn.insert(DbTables.contentMeta, {
          'course_id': model.id,
          'content_version': model.contentVersion,
          'updated_at': _clock.now().millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    } on Object {
      throw const CacheException('Could not store course content');
    }
    _notifier.notify({DbTables.units, DbTables.lessons, DbTables.exercises});
  }

  /// Emits the course outline now and again after every write to the units,
  /// lessons or lesson progress tables.
  Stream<CourseOutline> watchOutline(String courseId) {
    return Stream.multi((controller) {
      var closed = false;
      var running = false;
      var rerun = false;

      Future<void> refresh() async {
        if (running) {
          rerun = true;
          return;
        }
        running = true;
        do {
          rerun = false;
          try {
            final outline = await _readOutline(courseId);
            if (!closed) controller.add(outline);
          } on Object catch (error, stack) {
            if (!closed) controller.addError(error, stack);
          }
        } while (rerun && !closed);
        running = false;
      }

      // Subscribe before the first query so a write during it is not missed.
      final subscription = _notifier.changes
          .where((tables) => tables.any(_watchedTables.contains))
          .listen((_) => refresh());
      controller.onCancel = () {
        closed = true;
        return subscription.cancel();
      };
      refresh();
    });
  }

  Future<UnitModel> getUnit(String unitId) async {
    try {
      final rows = await _db.query(
        DbTables.units,
        where: 'id = ?',
        whereArgs: [unitId],
        limit: 1,
      );
      if (rows.isEmpty) throw const CacheException('Unit not found');
      return UnitModel.fromMap(rows.first);
    } on CacheException {
      rethrow;
    } on Object {
      throw const CacheException('Could not read unit');
    }
  }

  Future<CourseOutline> _readOutline(String courseId) async {
    try {
      return await _db.transaction((txn) async {
        final unitRows = await txn.query(
          DbTables.units,
          columns: [
            'id',
            'course_id',
            'position',
            'title',
            'description',
            'color',
          ],
          where: 'course_id = ?',
          whereArgs: [courseId],
          orderBy: 'position',
        );
        final lessonRows = await txn.rawQuery(
          'SELECT l.* FROM ${DbTables.lessons} l '
          'JOIN ${DbTables.units} u ON u.id = l.unit_id '
          'WHERE u.course_id = ? ORDER BY u.position, l.position',
          [courseId],
        );
        final progressRows = await txn.query(
          DbTables.lessonProgress,
          where: 'course_id = ?',
          whereArgs: [courseId],
        );

        final lessonsByUnit = <String, List<CourseLesson>>{};
        for (final row in lessonRows) {
          final lesson = LessonModel.fromMap(row);
          lessonsByUnit
              .putIfAbsent(lesson.unitId, () => [])
              .add(lesson.toEntity());
        }
        final units = [
          for (final row in unitRows)
            (() {
              final unit = UnitModel.fromMap(row);
              return unit.toEntity(lessonsByUnit[unit.id] ?? const []);
            })(),
        ];
        final progress = {
          for (final row in progressRows)
            (row['lesson_id']! as String): LessonProgressModel.fromMap(row)
                .toEntity(),
        };
        return CourseOutline(
          courseId: courseId,
          units: units,
          progress: progress,
        );
      });
    } on CacheException {
      rethrow;
    } on Object {
      throw const CacheException('Could not read course outline');
    }
  }
}

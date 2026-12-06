import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/models/exercise_model.dart';
import 'package:lingo_leap/features/course/data/models/lesson_model.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:sqflite/sqflite.dart';

class LessonLocalDataSource {
  const LessonLocalDataSource(this._db, this._notifier, this._clock);

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;

  Future<LessonContent> getLessonContent(String lessonId) async {
    try {
      return await _db.transaction((txn) async {
        final lessonRows = await txn.rawQuery(
          'SELECT l.*, u.course_id, u.title AS unit_title '
          'FROM ${DbTables.lessons} l '
          'JOIN ${DbTables.units} u ON u.id = l.unit_id '
          'WHERE l.id = ? LIMIT 1',
          [lessonId],
        );
        if (lessonRows.isEmpty) {
          throw const CacheException('Lesson not found');
        }
        final row = lessonRows.first;
        final lesson = LessonModel.fromMap(row).toEntity();
        final courseId = row['course_id']! as String;
        final unitTitle = row['unit_title']! as String;

        final exerciseRows = await txn.query(
          DbTables.exercises,
          where: 'lesson_id = ?',
          whereArgs: [lessonId],
          orderBy: 'position',
        );
        final exercises = [
          for (final ex in exerciseRows) ExerciseModel.fromMap(ex).toEntity(),
        ];

        return LessonContent(
          courseId: courseId,
          unitTitle: unitTitle,
          lesson: lesson,
          exercises: exercises,
        );
      });
    } on CacheException {
      rethrow;
    } on Object {
      throw const CacheException('Could not read lesson content');
    }
  }

  Future<void> markLessonStarted({
    required String lessonId,
    required String courseId,
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    var changed = false;
    try {
      await _db.transaction((txn) async {
        final existing = await txn.query(
          DbTables.lessonProgress,
          columns: ['started_at'],
          where: 'lesson_id = ?',
          whereArgs: [lessonId],
          limit: 1,
        );
        if (existing.isEmpty) {
          await txn.insert(DbTables.lessonProgress, {
            'lesson_id': lessonId,
            'course_id': courseId,
            'started_at': nowMs,
            'completed_at': null,
            'times_completed': 0,
            'updated_at': nowMs,
          });
          changed = true;
        } else if (existing.first['started_at'] == null) {
          await txn.update(
            DbTables.lessonProgress,
            {'started_at': nowMs, 'updated_at': nowMs},
            where: 'lesson_id = ?',
            whereArgs: [lessonId],
          );
          changed = true;
        }
      });
    } on Object {
      throw const CacheException('Could not update lesson start time');
    }
    if (changed) {
      _notifier.notify({DbTables.lessonProgress});
    }
  }

  /// Persists completion and returns `true` when this is the first completed
  /// lesson in [courseId].
  Future<bool> recordLessonCompleted({
    required String lessonId,
    required String courseId,
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    late final bool isFirstLesson;
    try {
      isFirstLesson = await _db.transaction((txn) async {
        final completedRows = await txn.rawQuery(
          'SELECT COUNT(*) AS cnt FROM ${DbTables.lessonProgress} '
          'WHERE course_id = ? AND completed_at IS NOT NULL',
          [courseId],
        );
        final previousCompleted = (completedRows.first['cnt'] as int?) ?? 0;

        final existing = await txn.query(
          DbTables.lessonProgress,
          columns: ['started_at', 'times_completed'],
          where: 'lesson_id = ?',
          whereArgs: [lessonId],
          limit: 1,
        );

        final startedAt = existing.isEmpty
            ? nowMs
            : (existing.first['started_at'] as int? ?? nowMs);
        final timesCompleted = existing.isEmpty
            ? 1
            : ((existing.first['times_completed'] as int? ?? 0) + 1);

        await txn.insert(DbTables.lessonProgress, {
          'lesson_id': lessonId,
          'course_id': courseId,
          'started_at': startedAt,
          'completed_at': nowMs,
          'times_completed': timesCompleted,
          'updated_at': nowMs,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        return previousCompleted == 0;
      });
    } on Object {
      throw const CacheException('Could not save lesson progress');
    }
    _notifier.notify({DbTables.lessonProgress});
    return isFirstLesson;
  }
}

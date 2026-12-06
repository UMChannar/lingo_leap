import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/datasources/course_local_data_source.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../course/data/models/course_content_model_test.dart'
    show validCourse;

class _AdjustableClock implements Clock {
  _AdjustableClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late _AdjustableClock clock;
  late LessonLocalDataSource source;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    clock = _AdjustableClock(DateTime.utc(2026, 3, 1, 10));
    source = LessonLocalDataSource(db, notifier, clock);

    final courseSource = CourseLocalDataSource(db, notifier, clock);
    final model = CourseContentModel.fromJson(
      validCourse(),
      expectedCourseId: 'es_en',
    );
    await courseSource.replaceContent(model);
  });

  tearDown(() async {
    await notifier.dispose();
    if (db.isOpen) await db.close();
  });

  test(
    'getLessonContent reads lesson metadata and ordered exercises',
    () async {
      final content = await source.getLessonContent('es_en.u1.l1');

      expect(content.courseId, 'es_en');
      expect(content.unitTitle, 'Greetings');
      expect(content.lesson.id, 'es_en.u1.l1');
      expect(content.lesson.title, 'Hello!');
      expect(content.exercises, hasLength(1));
      expect(content.exercises.first, isA<SpeakExercise>());
    },
  );

  test('getLessonContent throws CacheException for unknown lesson', () async {
    await expectLater(
      source.getLessonContent('es_en.u99.l1'),
      throwsA(isA<CacheException>()),
    );
  });

  test('markLessonStarted inserts progress row and notifies once', () async {
    final notifications = <Set<String>>[];
    final sub = notifier.changes.listen(notifications.add);
    addTearDown(sub.cancel);

    await source.markLessonStarted(lessonId: 'es_en.u1.l1', courseId: 'es_en');

    final rows = await db.query(
      DbTables.lessonProgress,
      where: 'lesson_id = ?',
      whereArgs: ['es_en.u1.l1'],
    );
    expect(rows, hasLength(1));
    expect(rows.first['started_at'], clock.current.millisecondsSinceEpoch);
    expect(rows.first['completed_at'], isNull);
    expect(rows.first['times_completed'], 0);

    // Calling again preserves started_at and emits no extra notification.
    clock.current = DateTime.utc(2026, 3, 1, 11);
    await source.markLessonStarted(lessonId: 'es_en.u1.l1', courseId: 'es_en');
    await Future<void>.delayed(Duration.zero);

    expect(notifications, [
      {DbTables.lessonProgress},
    ]);
  });

  test('recordLessonCompleted tracks first completion, preserves started_at and increments count', () async {
    final notifications = <Set<String>>[];
    final sub = notifier.changes.listen(notifications.add);
    addTearDown(sub.cancel);

    final startMs = clock.current.millisecondsSinceEpoch;
    await source.markLessonStarted(lessonId: 'es_en.u1.l1', courseId: 'es_en');

    clock.current = DateTime.utc(2026, 3, 1, 10, 5);
    final firstResult = await source.recordLessonCompleted(
      lessonId: 'es_en.u1.l1',
      courseId: 'es_en',
    );
    expect(firstResult, isTrue);

    final afterFirst = await db.query(
      DbTables.lessonProgress,
      where: 'lesson_id = ?',
      whereArgs: ['es_en.u1.l1'],
    );
    expect(afterFirst.first['started_at'], startMs);
    expect(
      afterFirst.first['completed_at'],
      clock.current.millisecondsSinceEpoch,
    );
    expect(afterFirst.first['times_completed'], 1);

    // Replaying the same lesson is no longer the first completion.
    clock.current = DateTime.utc(2026, 3, 1, 10, 10);
    final secondResult = await source.recordLessonCompleted(
      lessonId: 'es_en.u1.l1',
      courseId: 'es_en',
    );
    expect(secondResult, isFalse);

    final afterSecond = await db.query(
      DbTables.lessonProgress,
      where: 'lesson_id = ?',
      whereArgs: ['es_en.u1.l1'],
    );
    expect(afterSecond.first['times_completed'], 2);

    // Completing a second lesson in the same course also returns false.
    final checkpointResult = await source.recordLessonCompleted(
      lessonId: 'es_en.u1.cp',
      courseId: 'es_en',
    );
    expect(checkpointResult, isFalse);

    await Future<void>.delayed(Duration.zero);
    expect(notifications, hasLength(4));
  });
}

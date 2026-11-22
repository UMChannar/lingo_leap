import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/datasources/course_local_data_source.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/course_content_model_test.dart' show validCourse;

class _FixedClock implements Clock {
  @override
  DateTime now() => DateTime.utc(2026, 1, 1);
}

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late CourseLocalDataSource source;

  CourseContentModel content({
    int version = 1,
    String unitTitle = 'Greetings',
  }) {
    final json = validCourse();
    json['contentVersion'] = version;
    ((json['units']! as List).first as Map)['title'] = unitTitle;
    return CourseContentModel.fromJson(json, expectedCourseId: 'es_en');
  }

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    source = CourseLocalDataSource(db, notifier, _FixedClock());
  });

  tearDown(() async {
    await notifier.dispose();
    if (db.isOpen) await db.close();
  });

  test('no version is stored before the first import', () async {
    expect(await source.storedContentVersion('es_en'), isNull);
  });

  test('replaceContent inserts rows and the version', () async {
    await source.replaceContent(content(version: 4));

    expect(await source.storedContentVersion('es_en'), 4);
    expect(await db.query(DbTables.units), hasLength(1));
    expect(await db.query(DbTables.lessons), hasLength(2));
    expect(await db.query(DbTables.exercises), hasLength(2));
    final meta = (await db.query(DbTables.contentMeta)).single;
    expect(meta['updated_at'], DateTime.utc(2026, 1, 1).millisecondsSinceEpoch);
  });

  test('a second replace swaps content but keeps lesson progress', () async {
    await source.replaceContent(content());
    await db.insert(DbTables.lessonProgress, {
      'lesson_id': 'es_en.u1.l1',
      'course_id': 'es_en',
      'completed_at': 5,
      'times_completed': 1,
      'updated_at': 5,
    });

    await source.replaceContent(content(version: 2, unitTitle: 'Renamed'));

    expect(await source.storedContentVersion('es_en'), 2);
    final units = await db.query(DbTables.units);
    expect(units.single['title'], 'Renamed');
    expect(await db.query(DbTables.lessons), hasLength(2));
    expect(await db.query(DbTables.lessonProgress), hasLength(1));
  });

  test('replaceContent notifies units, lessons and exercises once', () async {
    final events = <Set<String>>[];
    final sub = notifier.changes.listen(events.add);
    addTearDown(sub.cancel);

    await source.replaceContent(content());
    await Future<void>.delayed(Duration.zero);

    expect(events, [
      {DbTables.units, DbTables.lessons, DbTables.exercises},
    ]);
  });

  test('replaceContent on a closed database throws CacheException', () async {
    await db.close();
    await expectLater(
      source.replaceContent(content()),
      throwsA(isA<CacheException>()),
    );
  });

  test('getUnit returns the unit with its guidebook', () async {
    await source.replaceContent(content());
    final unit = await source.getUnit('es_en.u1');
    expect(unit.toGuidebookEntity().keyPhrases.single.target, 'Hola');
  });

  test('getUnit throws CacheException for an unknown unit', () async {
    await expectLater(source.getUnit('nope'), throwsA(isA<CacheException>()));
  });

  test(
    'watchOutline emits initially and again after progress changes',
    () async {
      await source.replaceContent(content());
      final emitted = <int>[];
      final sub = source
          .watchOutline('es_en')
          .listen((o) => emitted.add(o.progress.length));
      addTearDown(sub.cancel);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(emitted, [0]);

      await db.insert(DbTables.lessonProgress, {
        'lesson_id': 'es_en.u1.l1',
        'course_id': 'es_en',
        'completed_at': 5,
        'times_completed': 1,
        'updated_at': 5,
      });
      notifier.notify({DbTables.lessonProgress});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(emitted, [0, 1]);
    },
  );

  test('watchOutline ignores unrelated table changes', () async {
    await source.replaceContent(content());
    final outlines = <int>[];
    final first = Completer<void>();
    final sub = source.watchOutline('es_en').listen((o) {
      outlines.add(o.units.length);
      if (!first.isCompleted) first.complete();
    });
    addTearDown(sub.cancel);
    await first.future;

    notifier.notify({DbTables.userStats});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(outlines, hasLength(1));
  });

  test('watchOutline re-emits after a reseed', () async {
    await source.replaceContent(content());
    final titles = <String>[];
    final second = Completer<void>();
    final sub = source.watchOutline('es_en').listen((o) {
      titles.add(o.units.single.title);
      if (titles.length == 2) second.complete();
    });
    addTearDown(sub.cancel);

    await Future<void>.delayed(const Duration(milliseconds: 50));
    await source.replaceContent(content(version: 2, unitTitle: 'Renamed'));
    await second.future;
    expect(titles, ['Greetings', 'Renamed']);
  });
}

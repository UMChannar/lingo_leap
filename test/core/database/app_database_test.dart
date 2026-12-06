import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/migrations.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Set<String>> _tables(Database db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );
  return rows.map((r) => r['name']! as String).toSet();
}

void main() {
  sqfliteFfiInit();

  test('latest version is 4', () {
    expect(Migrations.latestVersion, 4);
  });

  test('opens with user_stats table and foreign keys on', () async {
    final db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);

    final columns = (await db.rawQuery('PRAGMA table_info(user_stats)'))
        .map((row) => row['name'])
        .toSet();
    expect(columns, {
      'id',
      'course_id',
      'learning_reason',
      'start_level',
      'daily_goal',
      'reminder_minutes',
      'reminders_enabled',
      'created_at',
      'updated_at',
      'total_xp',
      'gems',
      'hearts',
      'hearts_last_regen_at',
      'streak_current',
      'streak_longest',
      'streak_last_active_date',
      'streak_freezes',
    });

    final fk = await db.rawQuery('PRAGMA foreign_keys');
    expect(fk.first['foreign_keys'], 1);
  });

  test('a fresh open creates every v4 table', () async {
    final db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);

    expect(
      await _tables(db),
      containsAll([
        'user_stats',
        'units',
        'lessons',
        'exercises',
        'content_meta',
        'lesson_progress',
        'xp_log',
        'words',
        'mistakes',
      ]),
    );
  });

  test('upgrading from v1 keeps data and adds the v2 tables', () async {
    final dir = await Directory.systemTemp.createTemp('lingo_leap_db');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'upgrade.db');

    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          for (final statement in Migrations.all[1]!) {
            await db.execute(statement);
          }
        },
      ),
    );
    await v1.insert('user_stats', {
      'id': 'row-1',
      'course_id': 'es_en',
      'learning_reason': 'travel',
      'start_level': 'scratch',
      'daily_goal': 'regular',
      'reminder_minutes': 1140,
      'reminders_enabled': 0,
      'created_at': 1,
      'updated_at': 1,
    });
    await v1.close();

    final db = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    addTearDown(db.close);

    final rows = await db.query('user_stats');
    expect(rows.single['id'], 'row-1');
    expect(rows.single['hearts'], 5);
    expect(rows.single['total_xp'], 0);
    expect(await _tables(db), contains('lesson_progress'));
    expect(await _tables(db), contains('units'));
    expect(await _tables(db), contains('xp_log'));
  });

  test('deleting a unit cascades to lessons and exercises', () async {
    final db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);

    await db.insert('units', {
      'id': 'u1',
      'course_id': 'es_en',
      'position': 0,
      'title': 'T',
      'description': 'D',
      'color': 'leap',
      'guidebook': '{}',
    });
    await db.insert('lessons', {
      'id': 'l1',
      'unit_id': 'u1',
      'position': 0,
      'kind': 'lesson',
      'title': 'L',
    });
    await db.insert('exercises', {
      'id': 'e1',
      'lesson_id': 'l1',
      'position': 0,
      'type': 'speak',
      'data': '{}',
    });
    await db.insert('lesson_progress', {
      'lesson_id': 'l1',
      'course_id': 'es_en',
      'times_completed': 1,
      'updated_at': 1,
    });

    await db.delete('units', where: 'id = ?', whereArgs: ['u1']);

    expect(await db.query('lessons'), isEmpty);
    expect(await db.query('exercises'), isEmpty);
    expect(await db.query('lesson_progress'), hasLength(1));
  });
}

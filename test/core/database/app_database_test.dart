import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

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
    });

    final fk = await db.rawQuery('PRAGMA foreign_keys');
    expect(fk.first['foreign_keys'], 1);
  });
}

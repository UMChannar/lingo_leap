import 'package:lingo_leap/core/database/migrations.dart';
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static Future<Database> open({
    required DatabaseFactory factory,
    required String path,
  }) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: Migrations.latestVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _migrate(db, 1, version),
        onUpgrade: (db, oldVersion, newVersion) =>
            _migrate(db, oldVersion + 1, newVersion),
      ),
    );
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    final batch = db.batch();
    for (var v = from; v <= to; v++) {
      for (final statement in Migrations.all[v] ?? const <String>[]) {
        batch.execute(statement);
      }
    }
    await batch.commit(noResult: true);
  }
}

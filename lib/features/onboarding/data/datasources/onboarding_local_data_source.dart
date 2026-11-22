import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/onboarding/data/models/learning_preferences_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class OnboardingLocalDataSource {
  const OnboardingLocalDataSource(
    this._db,
    this._prefs,
    this._uuid,
    this._clock,
  );

  final Database _db;
  final PreferencesService _prefs;
  final Uuid _uuid;
  final Clock _clock;

  Future<void> saveAndMarkComplete(LearningPreferencesModel model) async {
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      await _db.transaction((txn) async {
        final existing = await txn.query(
          DbTables.userStats,
          columns: ['id'],
          limit: 1,
        );
        if (existing.isEmpty) {
          await txn.insert(DbTables.userStats, {
            'id': _uuid.v4(),
            ...model.toMap(),
            'created_at': nowMs,
            'updated_at': nowMs,
          });
        } else {
          await txn.update(
            DbTables.userStats,
            {...model.toMap(), 'updated_at': nowMs},
            where: 'id = ?',
            whereArgs: [existing.first['id']],
          );
        }
      });
      await _prefs.setOnboardingSeen(true);
    } on Object {
      throw const CacheException('Could not save learning preferences');
    }
  }

  bool isOnboardingComplete() => _prefs.onboardingSeen;
}

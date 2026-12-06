import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:sqflite/sqflite.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(
    this._db,
    this._prefs,
    this._notifier,
    this._clock,
  );

  final Database _db;
  final PreferencesService _prefs;
  final DbChangeNotifier _notifier;
  final Clock _clock;

  static const int _defaultReminderMinutes = 19 * 60;

  Future<AppSettings> getSettings() async {
    try {
      final rows = await _db.query(DbTables.userStats, limit: 1);
      final row = rows.isEmpty ? null : rows.first;
      return AppSettings(
        dailyGoal: _parseGoal(row?['daily_goal'] as String?),
        remindersEnabled: ((row?['reminders_enabled'] as int?) ?? 0) == 1,
        reminderMinutes:
            (row?['reminder_minutes'] as int?) ?? _defaultReminderMinutes,
        soundEffectsEnabled: _prefs.soundEffectsEnabled,
        speakingExercisesEnabled: _prefs.speakingExercisesEnabled,
        listeningExercisesEnabled: _prefs.listeningExercisesEnabled,
        themePreference: AppThemePreference.fromName(_prefs.themeMode),
      );
    } on Object {
      throw const CacheException('Could not load settings');
    }
  }

  Future<AppSettings> updateDailyGoal(DailyGoal goal) async {
    try {
      await _updateUserStats({'daily_goal': goal.name});
      return await getSettings();
    } on Object {
      throw const CacheException('Could not update daily goal');
    }
  }

  Future<AppSettings> updateReminder({
    required bool enabled,
    required int minutes,
  }) async {
    try {
      await _updateUserStats({
        'reminders_enabled': enabled ? 1 : 0,
        'reminder_minutes': minutes,
      });
      return await getSettings();
    } on Object {
      throw const CacheException('Could not update reminder');
    }
  }

  Future<AppSettings> updateAudioPreferences(
    UpdateAudioPreferencesParams params,
  ) async {
    try {
      if (params.soundEffectsEnabled != null) {
        await _prefs.setSoundEffectsEnabled(params.soundEffectsEnabled!);
      }
      if (params.speakingExercisesEnabled != null) {
        await _prefs.setSpeakingExercisesEnabled(
          params.speakingExercisesEnabled!,
        );
      }
      if (params.listeningExercisesEnabled != null) {
        await _prefs.setListeningExercisesEnabled(
          params.listeningExercisesEnabled!,
        );
      }
      return await getSettings();
    } on Object {
      throw const CacheException('Could not update audio preferences');
    }
  }

  Future<AppSettings> updateThemePreference(
    AppThemePreference preference,
  ) async {
    try {
      await _prefs.setThemeMode(preference.name);
      return await getSettings();
    } on Object {
      throw const CacheException('Could not update theme');
    }
  }

  Future<void> resetLocalProgress() async {
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      await _db.transaction((txn) async {
        await txn.delete(DbTables.lessonProgress);
        await txn.delete(DbTables.xpLog);
        await txn.delete(DbTables.words);
        await txn.delete(DbTables.mistakes);
        await txn.update(DbTables.userStats, {
          'total_xp': 0,
          'gems': 0,
          'hearts': HeartsCalculator.maxHearts,
          'hearts_last_regen_at': null,
          'streak_current': 0,
          'streak_longest': 0,
          'streak_last_active_date': null,
          'streak_freezes': 0,
          'updated_at': nowMs,
        });
      });
      await _prefs.setSpeakDisabledUntil(null);
      _notifier.notify(const {
        DbTables.userStats,
        DbTables.lessonProgress,
        DbTables.xpLog,
        DbTables.words,
        DbTables.mistakes,
      });
    } on Object {
      throw const CacheException('Could not reset local progress');
    }
  }

  Future<void> _updateUserStats(Map<String, Object?> values) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    final rows = await _db.query(DbTables.userStats, columns: ['id'], limit: 1);
    if (rows.isEmpty) return;
    await _db.update(
      DbTables.userStats,
      {...values, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [rows.first['id']],
    );
    _notifier.notify(const {DbTables.userStats});
  }

  DailyGoal _parseGoal(String? name) {
    if (name == null) return DailyGoal.regular;
    for (final goal in DailyGoal.values) {
      if (goal.name == name) return goal;
    }
    return DailyGoal.regular;
  }
}

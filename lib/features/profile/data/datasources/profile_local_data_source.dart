import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';
import 'package:lingo_leap/features/profile/domain/services/achievement_evaluator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:sqflite/sqflite.dart';

class ProfileLocalDataSource {
  const ProfileLocalDataSource(
    this._db,
    this._notifier,
    this._clock,
    this._streakService,
    this._achievementEvaluator,
  );

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final StreakService _streakService;
  final AchievementEvaluator _achievementEvaluator;

  static const Set<String> _watchedTables = {
    DbTables.userStats,
    DbTables.lessonProgress,
    DbTables.words,
    DbTables.xpLog,
  };

  Stream<ProfileSummary> watchProfile() async* {
    yield await getProfile();
    await for (final changed in _notifier.changes) {
      if (changed.any(_watchedTables.contains)) {
        yield await getProfile();
      }
    }
  }

  Future<ProfileSummary> getProfile() async {
    try {
      final now = _clock.now();
      final statsRows = await _db.query(DbTables.userStats, limit: 1);
      final stats = statsRows.isEmpty ? null : statsRows.first;

      final courseId = (stats?['course_id'] as String?) ?? 'es_en';
      final createdAtMs = stats?['created_at'] as int?;
      final joinedAt = createdAtMs == null
          ? now
          : DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true);
      final totalXp = (stats?['total_xp'] as int?) ?? 0;
      final gems = (stats?['gems'] as int?) ?? 0;
      final storedStreak = (stats?['streak_current'] as int?) ?? 0;
      final longestStreak = (stats?['streak_longest'] as int?) ?? 0;
      final lastActiveDate = stats?['streak_last_active_date'] as String?;
      final freezes = (stats?['streak_freezes'] as int?) ?? 0;
      final streakCurrent = _streakService.effectiveStreak(
        currentStreak: storedStreak,
        lastActiveDate: lastActiveDate,
        freezes: freezes,
        now: now,
      );

      final lessonsRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.lessonProgress} '
        'WHERE times_completed > 0',
      );
      final lessonsCompleted = (lessonsRows.first['count'] as int?) ?? 0;

      final checkpointRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.lessonProgress} '
        "WHERE times_completed > 0 AND lesson_id LIKE '%.cp'",
      );
      final checkpointsCompleted = (checkpointRows.first['count'] as int?) ?? 0;

      final wordsRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.words}',
      );
      final wordsLearned = (wordsRows.first['count'] as int?) ?? 0;

      final localNow = now.toLocal();
      final days = List<DateTime>.generate(
        7,
        (i) => DateTime(
          localNow.year,
          localNow.month,
          localNow.day,
        ).subtract(Duration(days: 6 - i)),
      );
      final keys = days.map(_streakService.localDateKey).toList();
      final xpRows = await _db.query(
        DbTables.xpLog,
        where: 'date >= ?',
        whereArgs: [keys.first],
      );
      final xpByDate = {
        for (final row in xpRows)
          row['date']! as String: (row['xp'] as int?) ?? 0,
      };
      final last7DaysXp = [
        for (var i = 0; i < days.length; i++)
          DailyXpPoint(
            dateKey: keys[i],
            weekday: days[i].weekday,
            xp: xpByDate[keys[i]] ?? 0,
          ),
      ];

      final achievements = _achievementEvaluator.evaluate(
        lessonsCompleted: lessonsCompleted,
        checkpointsCompleted: checkpointsCompleted,
        streakLongest: longestStreak,
        totalXp: totalXp,
        wordsLearned: wordsLearned,
      );

      return ProfileSummary(
        joinedAt: joinedAt,
        courseId: courseId,
        totalXp: totalXp,
        streakCurrent: streakCurrent,
        streakLongest: longestStreak,
        gems: gems,
        lessonsCompleted: lessonsCompleted,
        wordsLearned: wordsLearned,
        leagueTier: LeagueTier.forTotalXp(totalXp),
        last7DaysXp: List.unmodifiable(last7DaysXp),
        achievements: achievements,
      );
    } on Object {
      throw const CacheException('Could not load profile summary');
    }
  }
}

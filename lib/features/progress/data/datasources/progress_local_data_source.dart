import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/domain/services/xp_calculator.dart';
import 'package:sqflite/sqflite.dart';

class ProgressLocalDataSource {
  const ProgressLocalDataSource(
    this._db,
    this._notifier,
    this._clock,
    this._xpCalculator,
    this._heartsCalculator,
    this._streakService,
  );

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final XpCalculator _xpCalculator;
  final HeartsCalculator _heartsCalculator;
  final StreakService _streakService;

  static const Set<String> _watchedTables = {
    DbTables.userStats,
    DbTables.xpLog,
  };

  Stream<UserProgress> watchProgress() async* {
    yield await getProgress();
    await for (final changed in _notifier.changes) {
      if (changed.any(_watchedTables.contains)) {
        yield await getProgress();
      }
    }
  }

  Future<UserProgress> getProgress() async {
    try {
      final now = _clock.now();
      final row = await _readUserStatsRow(_db);
      if (row == null) {
        return UserProgress(
          totalXp: 0,
          dailyGoalXp: DailyGoal.regular.xpTarget,
          todayXp: 0,
          gems: 0,
          hearts: HeartsCalculator.maxHearts,
          heartsLastRegenAt: null,
          streakCurrent: 0,
          streakLongest: 0,
          streakLastActiveDate: null,
          streakFreezes: 0,
        );
      }

      final todayKey = _streakService.localDateKey(now);
      final todayXp = await _readXpForDate(_db, todayKey);
      final activeDates = await _readRecentActiveDates(_db);

      final storedHearts =
          (row['hearts'] as int?) ?? HeartsCalculator.maxHearts;
      final storedRegenMs = row['hearts_last_regen_at'] as int?;
      final storedRegenAt = storedRegenMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(storedRegenMs, isUtc: true);
      final heartSnapshot = _heartsCalculator.heartsAt(
        storedHearts: storedHearts,
        lastRegenAt: storedRegenAt,
        now: now,
      );

      if (heartSnapshot.hearts != storedHearts ||
          heartSnapshot.lastRegenAt?.millisecondsSinceEpoch != storedRegenMs) {
        await _db.update(
          DbTables.userStats,
          {
            'hearts': heartSnapshot.hearts,
            'hearts_last_regen_at':
                heartSnapshot.lastRegenAt?.millisecondsSinceEpoch,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }

      final storedStreak = (row['streak_current'] as int?) ?? 0;
      final longestStreak = (row['streak_longest'] as int?) ?? 0;
      final lastActiveDate = row['streak_last_active_date'] as String?;
      final freezes = (row['streak_freezes'] as int?) ?? 0;
      final effectiveStreak = _streakService.effectiveStreak(
        currentStreak: storedStreak,
        lastActiveDate: lastActiveDate,
        freezes: freezes,
        now: now,
      );

      return UserProgress(
        totalXp: (row['total_xp'] as int?) ?? 0,
        dailyGoalXp: _dailyGoalXp(row['daily_goal'] as String?),
        todayXp: todayXp,
        gems: (row['gems'] as int?) ?? 0,
        hearts: heartSnapshot.hearts,
        heartsLastRegenAt: heartSnapshot.lastRegenAt,
        streakCurrent: effectiveStreak,
        streakLongest: longestStreak,
        streakLastActiveDate: lastActiveDate,
        streakFreezes: freezes,
        activeDates: activeDates,
      );
    } on CacheException {
      rethrow;
    } on Object {
      throw const CacheException('Could not read user progress');
    }
  }

  Future<int> consumeHeart() async {
    try {
      final now = _clock.now();
      final nextHearts = await _db.transaction((txn) async {
        final row = await _readUserStatsRow(txn);
        if (row == null) return HeartsCalculator.maxHearts;

        final storedHearts =
            (row['hearts'] as int?) ?? HeartsCalculator.maxHearts;
        final storedRegenMs = row['hearts_last_regen_at'] as int?;
        final storedRegenAt = storedRegenMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(storedRegenMs, isUtc: true);

        final updated = _heartsCalculator.loseOne(
          storedHearts: storedHearts,
          lastRegenAt: storedRegenAt,
          now: now,
        );

        await txn.update(
          DbTables.userStats,
          {
            'hearts': updated.hearts,
            'hearts_last_regen_at': updated.lastRegenAt?.millisecondsSinceEpoch,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        return updated.hearts;
      });
      _notifier.notify(const {DbTables.userStats});
      return nextHearts;
    } on Object {
      throw const CacheException('Could not update hearts');
    }
  }

  Future<int> earnPracticeHeart() async {
    try {
      final now = _clock.now();
      final nextHearts = await _db.transaction((txn) async {
        final row = await _readUserStatsRow(txn);
        if (row == null) return HeartsCalculator.maxHearts;

        final storedHearts =
            (row['hearts'] as int?) ?? HeartsCalculator.maxHearts;
        final storedRegenMs = row['hearts_last_regen_at'] as int?;
        final storedRegenAt = storedRegenMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(storedRegenMs, isUtc: true);

        final current = _heartsCalculator.heartsAt(
          storedHearts: storedHearts,
          lastRegenAt: storedRegenAt,
          now: now,
        );
        final updatedHearts = (current.hearts + 1).clamp(
          0,
          HeartsCalculator.maxHearts,
        );
        final nextRegenAt = updatedHearts >= HeartsCalculator.maxHearts
            ? null
            : current.lastRegenAt;

        await txn.update(
          DbTables.userStats,
          {
            'hearts': updatedHearts,
            'hearts_last_regen_at': nextRegenAt?.millisecondsSinceEpoch,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        return updatedHearts;
      });
      _notifier.notify(const {DbTables.userStats});
      return nextHearts;
    } on Object {
      throw const CacheException('Could not update hearts');
    }
  }

  Future<LessonRewardResult> recordLessonReward(
    RecordLessonRewardParams params,
  ) async {
    try {
      final now = _clock.now();
      final breakdown = _xpCalculator.calculate(
        exercisesCompleted: params.exercisesCompleted,
        mistakes: params.mistakes,
        maxCombo: params.maxCombo,
        isCheckpoint: params.isCheckpoint,
      );

      final result = await _db.transaction((txn) async {
        final row = await _readUserStatsRow(txn);
        final dailyGoalXp = _dailyGoalXp(row?['daily_goal'] as String?);
        final todayKey = _streakService.localDateKey(now);
        final previousTodayXp = await _readXpForDate(txn, todayKey);
        final nextTodayXp = previousTodayXp + breakdown.totalXp;

        await txn.insert(DbTables.xpLog, {
          'date': todayKey,
          'xp': nextTodayXp,
          'updated_at': now.millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        final wasGoalMetBefore = previousTodayXp >= dailyGoalXp;
        final isGoalMetNow = nextTodayXp >= dailyGoalXp;
        final dailyGoalMetNow = !wasGoalMetBefore && isGoalMetNow;

        if (row == null) {
          return LessonRewardResult(
            xpBreakdown: breakdown,
            dailyGoalMetNow: dailyGoalMetNow,
            streakAfter: isGoalMetNow ? 1 : 0,
            todayXpAfter: nextTodayXp,
            dailyGoalXp: dailyGoalXp,
          );
        }

        final storedStreak = (row['streak_current'] as int?) ?? 0;
        final longestStreak = (row['streak_longest'] as int?) ?? 0;
        final lastActiveDate = row['streak_last_active_date'] as String?;
        final freezes = (row['streak_freezes'] as int?) ?? 0;

        var nextStreak = storedStreak;
        var nextLongest = longestStreak;
        var nextLastActive = lastActiveDate;
        var nextFreezes = freezes;

        if (isGoalMetNow) {
          final streakUpdate = _streakService.recordDailyGoalMet(
            currentStreak: storedStreak,
            longestStreak: longestStreak,
            lastActiveDate: lastActiveDate,
            freezes: freezes,
            now: now,
          );
          nextStreak = streakUpdate.current;
          nextLongest = streakUpdate.longest;
          nextLastActive = streakUpdate.lastActiveDate;
          nextFreezes = streakUpdate.freezes;
        }

        final nextTotalXp =
            ((row['total_xp'] as int?) ?? 0) + breakdown.totalXp;
        final nextGems = ((row['gems'] as int?) ?? 0) + breakdown.gemsEarned;

        await txn.update(
          DbTables.userStats,
          {
            'total_xp': nextTotalXp,
            'gems': nextGems,
            'streak_current': nextStreak,
            'streak_longest': nextLongest,
            'streak_last_active_date': nextLastActive,
            'streak_freezes': nextFreezes,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );

        return LessonRewardResult(
          xpBreakdown: breakdown,
          dailyGoalMetNow: dailyGoalMetNow,
          streakAfter: nextStreak,
          todayXpAfter: nextTodayXp,
          dailyGoalXp: dailyGoalXp,
        );
      });

      _notifier.notify(_watchedTables);
      return result;
    } on Object {
      throw const CacheException('Could not save lesson rewards');
    }
  }

  Future<void> refillHeartsWithGems({required int costGems}) async {
    try {
      final now = _clock.now();
      await _db.transaction((txn) async {
        final row = await _readUserStatsRow(txn);
        if (row == null) return;
        final currentGems = (row['gems'] as int?) ?? 0;
        await txn.update(
          DbTables.userStats,
          {
            'hearts': HeartsCalculator.maxHearts,
            'hearts_last_regen_at': null,
            'gems': currentGems - costGems,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      });
      _notifier.notify(const {DbTables.userStats});
    } on Object {
      throw const CacheException('Could not refill hearts');
    }
  }

  Future<void> buyStreakFreezeWithGems({required int costGems}) async {
    try {
      final now = _clock.now();
      await _db.transaction((txn) async {
        final row = await _readUserStatsRow(txn);
        if (row == null) return;
        final currentGems = (row['gems'] as int?) ?? 0;
        final currentFreezes = (row['streak_freezes'] as int?) ?? 0;
        await txn.update(
          DbTables.userStats,
          {
            'streak_freezes': currentFreezes + 1,
            'gems': currentGems - costGems,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      });
      _notifier.notify(const {DbTables.userStats});
    } on Object {
      throw const CacheException('Could not purchase streak freeze');
    }
  }

  Future<Map<String, Object?>?> _readUserStatsRow(DatabaseExecutor db) async {
    final rows = await db.query(DbTables.userStats, limit: 1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<int> _readXpForDate(DatabaseExecutor db, String dateKey) async {
    final rows = await db.query(
      DbTables.xpLog,
      columns: ['xp'],
      where: 'date = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first['xp'] as int?) ?? 0;
  }

  Future<Set<String>> _readRecentActiveDates(DatabaseExecutor db) async {
    final rows = await db.query(
      DbTables.xpLog,
      columns: ['date'],
      where: 'xp > 0',
      orderBy: 'date DESC',
      limit: 14,
    );
    return rows.map((r) => r['date']! as String).toSet();
  }

  int _dailyGoalXp(String? goalName) {
    if (goalName == null) return DailyGoal.regular.xpTarget;
    for (final goal in DailyGoal.values) {
      if (goal.name == goalName) return goal.xpTarget;
    }
    return DailyGoal.regular.xpTarget;
  }
}

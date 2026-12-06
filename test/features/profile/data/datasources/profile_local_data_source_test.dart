import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:lingo_leap/features/profile/domain/services/achievement_evaluator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late ProfileLocalDataSource dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    dataSource = ProfileLocalDataSource(
      db,
      notifier,
      _FixedClock(DateTime(2026, 3, 11, 10)),
      const StreakService(),
      const AchievementEvaluator(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test(
    'aggregates stats, 7-day XP series and achievements from SQLite',
    () async {
      await db.insert(DbTables.userStats, {
        'id': 'u1',
        'course_id': 'es_en',
        'learning_reason': 'travel',
        'start_level': 'scratch',
        'daily_goal': 'regular',
        'reminder_minutes': 1140,
        'reminders_enabled': 0,
        'total_xp': 120,
        'streak_current': 2,
        'streak_longest': 2,
        'streak_last_active_date': '2026-03-11',
        'created_at': DateTime.utc(2026, 3, 1).millisecondsSinceEpoch,
        'updated_at': 1,
      });
      await db.insert(DbTables.lessonProgress, {
        'lesson_id': 'es_en.u1.l1',
        'course_id': 'es_en',
        'times_completed': 1,
        'updated_at': 1,
      });
      await db.insert(DbTables.xpLog, {
        'date': '2026-03-11',
        'xp': 40,
        'updated_at': 1,
      });

      final profile = await dataSource.getProfile();
      expect(profile.totalXp, 120);
      expect(profile.lessonsCompleted, 1);
      expect(profile.last7DaysXp, hasLength(7));
      expect(profile.last7DaysXp.last.xp, 40);
      expect(profile.achievements.first.unlocked, isTrue);
    },
  );
}

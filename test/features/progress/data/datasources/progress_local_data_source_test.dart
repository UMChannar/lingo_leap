import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/domain/services/xp_calculator.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MutableClock implements Clock {
  _MutableClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late _MutableClock clock;
  late ProgressLocalDataSource dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    clock = _MutableClock(DateTime(2026, 3, 10, 10));
    dataSource = ProgressLocalDataSource(
      db,
      notifier,
      clock,
      const XpCalculator(),
      const HeartsCalculator(),
      const StreakService(),
    );

    await db.insert(DbTables.userStats, {
      'id': 'u1',
      'course_id': 'es_en',
      'learning_reason': 'travel',
      'start_level': 'scratch',
      'daily_goal': 'regular', // 20 XP
      'reminder_minutes': 1140,
      'reminders_enabled': 0,
      'created_at': 1,
      'updated_at': 1,
    });
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test(
    'records lesson XP, gems, xp_log and increments streak when daily goal met',
    () async {
      final reward = await dataSource.recordLessonReward(
        const RecordLessonRewardParams(
          exercisesCompleted: 10,
          mistakes: 0,
          maxCombo: 10,
          isCheckpoint: false,
        ),
      );

      expect(reward.xpBreakdown.totalXp, 40);
      expect(reward.xpBreakdown.gemsEarned, 10);
      expect(reward.dailyGoalMetNow, isTrue);
      expect(reward.streakAfter, 1);
      expect(reward.todayXpAfter, 40);

      final progress = await dataSource.getProgress();
      expect(progress.totalXp, 40);
      expect(progress.todayXp, 40);
      expect(progress.gems, 10);
      expect(progress.streakCurrent, 1);
      expect(progress.streakLongest, 1);
      expect(progress.activeDates, contains('2026-03-10'));
    },
  );

  test('consumeHeart deducts heart and regenerates after 4 hours', () async {
    final afterLoss = await dataSource.consumeHeart();
    expect(afterLoss, 4);

    var progress = await dataSource.getProgress();
    expect(progress.hearts, 4);
    expect(progress.heartsLastRegenAt, isNotNull);

    clock.current = clock.current.add(const Duration(hours: 4, minutes: 1));
    progress = await dataSource.getProgress();
    expect(progress.hearts, 5);
    expect(progress.heartsLastRegenAt, isNull);
  });

  test('refillHeartsWithGems and buyStreakFreezeWithGems spend gems', () async {
    await db.update(DbTables.userStats, {'gems': 100, 'hearts': 2});

    await dataSource.refillHeartsWithGems(costGems: 50);
    var progress = await dataSource.getProgress();
    expect(progress.hearts, 5);
    expect(progress.gems, 50);

    await dataSource.buyStreakFreezeWithGems(costGems: 30);
    progress = await dataSource.getProgress();
    expect(progress.streakFreezes, 1);
    expect(progress.gems, 20);
  });
}

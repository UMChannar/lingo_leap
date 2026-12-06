import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/data/datasources/league_local_data_source.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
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
  late LeagueLocalDataSource dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    dataSource = LeagueLocalDataSource(
      db,
      notifier,
      _FixedClock(DateTime(2026, 3, 11, 10)),
      const LeagueRules(),
      const LeagueBotSeeder(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test(
    'ranks user among 20 bots using weekly XP and promotes when top',
    () async {
      await db.insert(DbTables.userStats, {
        'id': 'u1',
        'course_id': 'es_en',
        'learning_reason': 'travel',
        'start_level': 'scratch',
        'daily_goal': 'regular',
        'reminder_minutes': 1140,
        'reminders_enabled': 0,
        'total_xp': 500,
        'created_at': 1,
        'updated_at': 1,
      });
      await db.insert(DbTables.xpLog, {
        'date': '2026-03-11',
        'xp': 999,
        'updated_at': 1,
      });

      final standings = await dataSource.getStandings();
      expect(standings.members, hasLength(21));
      expect(standings.userRank, 1);
      expect(standings.userZone, LeagueZone.promotion);
      expect(standings.tier, LeagueTier.gold);
    },
  );
}

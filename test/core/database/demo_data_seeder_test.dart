import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/database/demo_data_seeder.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/data/datasources/league_local_data_source.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  sqfliteFfiInit();

  test(
    'seeds Unit 1 completion, 7-day XP, vocab and Top 6 league rank',
    () async {
      final db = await AppDatabase.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      addTearDown(db.close);
      final notifier = DbChangeNotifier();
      addTearDown(notifier.dispose);
      final prefs = _MockPreferencesService();
      when(() => prefs.setOnboardingSeen(true)).thenAnswer((_) async {});
      final clock = _FixedClock(DateTime(2026, 3, 12, 15));

      final seeder = DemoDataSeeder(
        db,
        prefs,
        notifier,
        clock,
        const StreakService(),
        const LeagueRules(),
        const LeagueBotSeeder(),
      );

      await seeder.seedIfEmpty();
      // Second call is a no-op (idempotent).
      await seeder.seedIfEmpty();

      final progressRows = await db.query(DbTables.lessonProgress);
      expect(progressRows, hasLength(6));

      final xpRows = await db.query(DbTables.xpLog);
      expect(xpRows, hasLength(7));

      final wordRows = await db.query(DbTables.words);
      expect(wordRows.length, greaterThanOrEqualTo(20));

      final leagueDs = LeagueLocalDataSource(
        db,
        notifier,
        clock,
        const LeagueRules(),
        const LeagueBotSeeder(),
      );
      final standings = await leagueDs.getStandings();
      expect(standings.userRank, lessThanOrEqualTo(6));
      expect(standings.userZone, LeagueZone.promotion);
      verify(() => prefs.setOnboardingSeen(true)).called(1);
    },
  );
}

import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:sqflite/sqflite.dart';

class LeagueLocalDataSource {
  const LeagueLocalDataSource(
    this._db,
    this._notifier,
    this._clock,
    this._rules,
    this._botSeeder,
  );

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final LeagueRules _rules;
  final LeagueBotSeeder _botSeeder;

  static const Set<String> _watchedTables = {
    DbTables.userStats,
    DbTables.xpLog,
  };

  Stream<LeagueStandings> watchStandings() async* {
    yield await getStandings();
    await for (final changed in _notifier.changes) {
      if (changed.any(_watchedTables.contains)) {
        yield await getStandings();
      }
    }
  }

  Future<LeagueStandings> getStandings() async {
    try {
      final now = _clock.now();
      final weekStart = _rules.weekStartKey(now);

      final statsRows = await _db.query(
        DbTables.userStats,
        columns: ['total_xp'],
        limit: 1,
      );
      final totalXp = statsRows.isEmpty
          ? 0
          : (statsRows.first['total_xp'] as int?) ?? 0;

      final weeklyRows = await _db.rawQuery(
        'SELECT COALESCE(SUM(xp), 0) AS weekly_xp '
        'FROM ${DbTables.xpLog} WHERE date >= ?',
        [weekStart],
      );
      final weeklyXp = (weeklyRows.first['weekly_xp'] as int?) ?? 0;

      final bots = _botSeeder.seedBots(weekStartKey: weekStart);
      final user = LeagueMember(
        id: 'current_user',
        name: 'You',
        initials: 'YOU',
        weeklyXp: weeklyXp,
        isCurrentUser: true,
      );

      final all = [...bots, user]
        ..sort((a, b) {
          final xpCompare = b.weeklyXp.compareTo(a.weeklyXp);
          if (xpCompare != 0) return xpCompare;
          if (a.isCurrentUser != b.isCurrentUser) {
            return a.isCurrentUser ? -1 : 1;
          }
          return a.name.compareTo(b.name);
        });

      final userIndex = all.indexWhere((m) => m.isCurrentUser);
      final userRank = userIndex + 1;
      final tier = LeagueTier.forTotalXp(totalXp);
      final zone = _rules.zoneForRank(rank: userRank, totalMembers: all.length);

      return LeagueStandings(
        tier: tier,
        weekStartDate: weekStart,
        members: List.unmodifiable(all),
        userRank: userRank,
        userZone: zone,
      );
    } on Object {
      throw const CacheException('Could not load weekly league standings');
    }
  }
}

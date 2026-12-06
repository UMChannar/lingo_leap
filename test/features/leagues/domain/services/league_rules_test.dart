import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';

void main() {
  const rules = LeagueRules();

  group('zoneForRank', () {
    test('top 7 are in promotion zone', () {
      expect(
        rules.zoneForRank(rank: 1, totalMembers: 21),
        LeagueZone.promotion,
      );
      expect(
        rules.zoneForRank(rank: 7, totalMembers: 21),
        LeagueZone.promotion,
      );
    });

    test('middle ranks are safe', () {
      expect(rules.zoneForRank(rank: 8, totalMembers: 21), LeagueZone.safe);
      expect(rules.zoneForRank(rank: 16, totalMembers: 21), LeagueZone.safe);
    });

    test('bottom 5 are in demotion zone', () {
      expect(
        rules.zoneForRank(rank: 17, totalMembers: 21),
        LeagueZone.demotion,
      );
      expect(
        rules.zoneForRank(rank: 21, totalMembers: 21),
        LeagueZone.demotion,
      );
    });
  });

  group('nextTierFor', () {
    test('promotes and demotes clamped to Bronze..Diamond', () {
      expect(
        rules.nextTierFor(LeagueTier.bronze, LeagueZone.promotion),
        LeagueTier.silver,
      );
      expect(
        rules.nextTierFor(LeagueTier.bronze, LeagueZone.demotion),
        LeagueTier.bronze,
      );
      expect(
        rules.nextTierFor(LeagueTier.diamond, LeagueZone.promotion),
        LeagueTier.diamond,
      );
      expect(
        rules.nextTierFor(LeagueTier.gold, LeagueZone.demotion),
        LeagueTier.silver,
      );
    });
  });

  test('LeagueBotSeeder produces 20 deterministic bots for a week', () {
    const seeder = LeagueBotSeeder();
    final a = seeder.seedBots(weekStartKey: '2026-03-09');
    final b = seeder.seedBots(weekStartKey: '2026-03-09');
    expect(a, hasLength(20));
    expect(a, b);
  });
}

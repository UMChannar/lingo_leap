import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';

class LeagueRules {
  const LeagueRules();

  static const int promotionCount = 7;
  static const int demotionCount = 5;

  LeagueZone zoneForRank({required int rank, required int totalMembers}) {
    if (rank <= promotionCount) return LeagueZone.promotion;
    if (totalMembers > promotionCount + demotionCount &&
        rank > totalMembers - demotionCount) {
      return LeagueZone.demotion;
    }
    return LeagueZone.safe;
  }

  LeagueTier nextTierFor(LeagueTier current, LeagueZone zone) {
    return switch (zone) {
      LeagueZone.promotion => current.promoted,
      LeagueZone.safe => current,
      LeagueZone.demotion => current.demoted,
    };
  }

  String weekStartKey(DateTime now) {
    final local = now.toLocal();
    final monday = DateTime(
      local.year,
      local.month,
      local.day,
    ).subtract(Duration(days: local.weekday - 1));
    final y = monday.year.toString().padLeft(4, '0');
    final m = monday.month.toString().padLeft(2, '0');
    final d = monday.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

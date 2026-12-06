import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';

class LeagueStandings extends Equatable {
  const LeagueStandings({
    required this.tier,
    required this.weekStartDate,
    required this.members,
    required this.userRank,
    required this.userZone,
  });

  final LeagueTier tier;
  final String weekStartDate;
  final List<LeagueMember> members;
  final int userRank;
  final LeagueZone userZone;

  @override
  List<Object?> get props => [tier, weekStartDate, members, userRank, userZone];
}

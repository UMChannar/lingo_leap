import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';

abstract interface class LeagueRepository {
  Stream<Result<LeagueStandings>> watchStandings();
}

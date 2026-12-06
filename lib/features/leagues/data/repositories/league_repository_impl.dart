import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/leagues/data/datasources/league_local_data_source.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/repositories/league_repository.dart';

class LeagueRepositoryImpl implements LeagueRepository {
  const LeagueRepositoryImpl(this._localDataSource);

  final LeagueLocalDataSource _localDataSource;

  @override
  Stream<Result<LeagueStandings>> watchStandings() =>
      guardStream(_localDataSource.watchStandings);
}

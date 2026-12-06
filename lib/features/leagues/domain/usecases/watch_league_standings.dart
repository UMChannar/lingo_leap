import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/repositories/league_repository.dart';

class WatchLeagueStandings implements StreamUseCase<LeagueStandings, NoParams> {
  const WatchLeagueStandings(this._repository);

  final LeagueRepository _repository;

  @override
  Stream<Result<LeagueStandings>> call(NoParams params) =>
      _repository.watchStandings();
}

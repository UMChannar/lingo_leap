import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/data/datasources/league_local_data_source.dart';
import 'package:lingo_leap/features/leagues/data/repositories/league_repository_impl.dart';
import 'package:lingo_leap/features/leagues/domain/repositories/league_repository.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:lingo_leap/features/leagues/domain/usecases/watch_league_standings.dart';
import 'package:lingo_leap/features/leagues/presentation/bloc/league_cubit.dart';
import 'package:sqflite/sqflite.dart';

void registerLeaguesFeature(GetIt sl) {
  sl
    ..registerLazySingleton<LeagueRules>(() => const LeagueRules())
    ..registerLazySingleton<LeagueBotSeeder>(() => const LeagueBotSeeder())
    ..registerLazySingleton<LeagueLocalDataSource>(
      () => LeagueLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
        sl<LeagueRules>(),
        sl<LeagueBotSeeder>(),
      ),
    )
    ..registerLazySingleton<LeagueRepository>(
      () => LeagueRepositoryImpl(sl<LeagueLocalDataSource>()),
    )
    ..registerLazySingleton<WatchLeagueStandings>(
      () => WatchLeagueStandings(sl<LeagueRepository>()),
    )
    ..registerFactory<LeagueCubit>(
      () => LeagueCubit(sl<WatchLeagueStandings>()),
    );
}

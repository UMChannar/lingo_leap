import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:lingo_leap/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:lingo_leap/features/profile/domain/repositories/profile_repository.dart';
import 'package:lingo_leap/features/profile/domain/services/achievement_evaluator.dart';
import 'package:lingo_leap/features/profile/domain/usecases/watch_profile_summary.dart';
import 'package:lingo_leap/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:sqflite/sqflite.dart';

void registerProfileFeature(GetIt sl) {
  sl
    ..registerLazySingleton<AchievementEvaluator>(
      () => const AchievementEvaluator(),
    )
    ..registerLazySingleton<ProfileLocalDataSource>(
      () => ProfileLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
        sl<StreakService>(),
        sl<AchievementEvaluator>(),
      ),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl<ProfileLocalDataSource>()),
    )
    ..registerLazySingleton<WatchProfileSummary>(
      () => WatchProfileSummary(sl<ProfileRepository>()),
    )
    ..registerFactory<ProfileCubit>(
      () => ProfileCubit(sl<WatchProfileSummary>()),
    );
}

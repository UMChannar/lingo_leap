import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:lingo_leap/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:lingo_leap/features/progress/domain/repositories/progress_repository.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/domain/services/xp_calculator.dart';
import 'package:lingo_leap/features/progress/domain/usecases/buy_streak_freeze.dart';
import 'package:lingo_leap/features/progress/domain/usecases/consume_heart.dart';
import 'package:lingo_leap/features/progress/domain/usecases/earn_practice_heart.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/record_lesson_reward.dart';
import 'package:lingo_leap/features/progress/domain/usecases/refill_hearts_with_gems.dart';
import 'package:lingo_leap/features/progress/domain/usecases/watch_user_progress.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:sqflite/sqflite.dart';

void registerProgressFeature(GetIt sl) {
  sl
    ..registerLazySingleton<XpCalculator>(() => const XpCalculator())
    ..registerLazySingleton<HeartsCalculator>(() => const HeartsCalculator())
    ..registerLazySingleton<StreakService>(() => const StreakService())
    ..registerLazySingleton<ProgressLocalDataSource>(
      () => ProgressLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
        sl<XpCalculator>(),
        sl<HeartsCalculator>(),
        sl<StreakService>(),
      ),
    )
    ..registerLazySingleton<ProgressRepository>(
      () => ProgressRepositoryImpl(sl<ProgressLocalDataSource>()),
    )
    ..registerLazySingleton<WatchUserProgress>(
      () => WatchUserProgress(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<GetUserProgress>(
      () => GetUserProgress(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<ConsumeHeart>(
      () => ConsumeHeart(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<EarnPracticeHeart>(
      () => EarnPracticeHeart(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<RecordLessonReward>(
      () => RecordLessonReward(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<RefillHeartsWithGems>(
      () => RefillHeartsWithGems(sl<ProgressRepository>()),
    )
    ..registerLazySingleton<BuyStreakFreeze>(
      () => BuyStreakFreeze(sl<ProgressRepository>()),
    )
    ..registerFactory<ProgressCubit>(
      () => ProgressCubit(
        sl<WatchUserProgress>(),
        sl<GetUserProgress>(),
        sl<RefillHeartsWithGems>(),
        sl<BuyStreakFreeze>(),
        sl<HeartsCalculator>(),
        sl<Clock>(),
      ),
    );
}

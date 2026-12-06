import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/datasources/course_content_asset_data_source.dart';
import 'package:lingo_leap/features/course/data/datasources/course_local_data_source.dart';
import 'package:lingo_leap/features/course/data/repositories/course_repository_impl.dart';
import 'package:lingo_leap/features/course/domain/repositories/course_repository.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';
import 'package:lingo_leap/features/course/domain/usecases/get_unit_guidebook.dart';
import 'package:lingo_leap/features/course/domain/usecases/seed_course_content.dart';
import 'package:lingo_leap/features/course/domain/usecases/watch_learning_path.dart';
import 'package:lingo_leap/features/course/presentation/bloc/guidebook_cubit.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/get_learning_preferences.dart';
import 'package:sqflite/sqflite.dart';

void registerCourseFeature(GetIt sl) {
  sl
    ..registerLazySingleton<CourseContentAssetDataSource>(
      () => CourseContentAssetDataSource(sl<AssetBundle>()),
    )
    ..registerLazySingleton<CourseLocalDataSource>(
      () => CourseLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton<CourseRepository>(
      () => CourseRepositoryImpl(
        sl<CourseContentAssetDataSource>(),
        sl<CourseLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<PathStateCalculator>(
      () => const PathStateCalculator(),
    )
    ..registerLazySingleton<SeedCourseContent>(
      () => SeedCourseContent(sl<CourseRepository>()),
    )
    ..registerLazySingleton<WatchLearningPath>(
      () =>
          WatchLearningPath(sl<CourseRepository>(), sl<PathStateCalculator>()),
    )
    ..registerLazySingleton<GetUnitGuidebook>(
      () => GetUnitGuidebook(sl<CourseRepository>()),
    )
    ..registerFactory<PathBloc>(
      () => PathBloc(
        sl<GetLearningPreferences>(),
        sl<SeedCourseContent>(),
        sl<WatchLearningPath>(),
      ),
    )
    ..registerFactory<GuidebookCubit>(
      () => GuidebookCubit(sl<GetUnitGuidebook>(), sl<TextToSpeechService>()),
    );
}

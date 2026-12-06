import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:lingo_leap/features/lesson/data/repositories/lesson_repository_impl.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:sqflite/sqflite.dart';

void registerLessonFeature(GetIt sl) {
  sl
    ..registerLazySingleton<LessonLocalDataSource>(
      () => LessonLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton<LessonRepository>(
      () => LessonRepositoryImpl(sl<LessonLocalDataSource>()),
    )
    ..registerLazySingleton<AnswerChecker>(() => const AnswerChecker())
    ..registerLazySingleton<LoadLesson>(
      () => LoadLesson(sl<LessonRepository>()),
    )
    ..registerLazySingleton<MarkLessonStarted>(
      () => MarkLessonStarted(sl<LessonRepository>()),
    )
    ..registerLazySingleton<CompleteLesson>(
      () => CompleteLesson(sl<LessonRepository>()),
    )
    ..registerFactory<LessonBloc>(
      () => LessonBloc(
        sl<LoadLesson>(),
        sl<MarkLessonStarted>(),
        sl<CompleteLesson>(),
        sl<AnswerChecker>(),
        sl<Clock>(),
      ),
    );
}

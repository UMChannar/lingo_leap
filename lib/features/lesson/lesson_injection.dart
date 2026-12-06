import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/services/speech_recognition_service.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:lingo_leap/features/lesson/data/repositories/lesson_repository_impl.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/disable_speaking_temporarily.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_learned_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_mistake.dart';
import 'package:lingo_leap/features/progress/domain/usecases/consume_heart.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/record_lesson_reward.dart';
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
      () => LoadLesson(
        sl<LessonRepository>(),
        sl<PreferencesService>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton<MarkLessonStarted>(
      () => MarkLessonStarted(sl<LessonRepository>()),
    )
    ..registerLazySingleton<CompleteLesson>(
      () => CompleteLesson(sl<LessonRepository>()),
    )
    ..registerLazySingleton<DisableSpeakingTemporarily>(
      () => DisableSpeakingTemporarily(sl<PreferencesService>(), sl<Clock>()),
    )
    ..registerFactory<LessonBloc>(
      () => LessonBloc(
        sl<LoadLesson>(),
        sl<MarkLessonStarted>(),
        sl<CompleteLesson>(),
        sl<DisableSpeakingTemporarily>(),
        sl<GetUserProgress>(),
        sl<ConsumeHeart>(),
        sl<RecordLessonReward>(),
        sl<AnswerChecker>(),
        sl<TextToSpeechService>(),
        sl<SpeechRecognitionService>(),
        sl<Clock>(),
        sl<RecordMistake>(),
        sl<RecordLearnedWords>(),
      ),
    );
}

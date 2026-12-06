import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/practice/data/datasources/practice_local_data_source.dart';
import 'package:lingo_leap/features/practice/data/repositories/practice_repository_impl.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';
import 'package:lingo_leap/features/practice/domain/services/sm2_scheduler.dart';
import 'package:lingo_leap/features/practice/domain/usecases/clear_mistake.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_mistake_exercises.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_practice_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_learned_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_mistake.dart';
import 'package:lingo_leap/features/practice/domain/usecases/review_word.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_vocabulary.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/mistakes_review_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_hub_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_session_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/vocabulary_cubit.dart';
import 'package:lingo_leap/features/progress/domain/usecases/earn_practice_heart.dart';
import 'package:sqflite/sqflite.dart';

void registerPracticeFeature(GetIt sl) {
  sl
    ..registerLazySingleton<Sm2Scheduler>(() => const Sm2Scheduler())
    ..registerLazySingleton<PracticeLocalDataSource>(
      () => PracticeLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
        sl<Clock>(),
        sl<Sm2Scheduler>(),
      ),
    )
    ..registerLazySingleton<PracticeRepository>(
      () => PracticeRepositoryImpl(sl<PracticeLocalDataSource>()),
    )
    ..registerLazySingleton<WatchPracticeOverview>(
      () => WatchPracticeOverview(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<WatchVocabulary>(
      () => WatchVocabulary(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<GetPracticeWords>(
      () => GetPracticeWords(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<GetMistakeExercises>(
      () => GetMistakeExercises(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<RecordLearnedWords>(
      () => RecordLearnedWords(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<ReviewWord>(
      () => ReviewWord(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<RecordMistake>(
      () => RecordMistake(sl<PracticeRepository>()),
    )
    ..registerLazySingleton<ClearMistake>(
      () => ClearMistake(sl<PracticeRepository>()),
    )
    ..registerFactory<PracticeHubCubit>(
      () => PracticeHubCubit(sl<WatchPracticeOverview>()),
    )
    ..registerFactory<PracticeSessionCubit>(
      () => PracticeSessionCubit(
        sl<GetPracticeWords>(),
        sl<ReviewWord>(),
        sl<EarnPracticeHeart>(),
        sl<TextToSpeechService>(),
      ),
    )
    ..registerFactory<MistakesReviewCubit>(
      () => MistakesReviewCubit(
        sl<GetMistakeExercises>(),
        sl<ClearMistake>(),
        sl<AnswerChecker>(),
      ),
    )
    ..registerFactory<VocabularyCubit>(
      () => VocabularyCubit(sl<WatchVocabulary>(), sl<TextToSpeechService>()),
    );
}

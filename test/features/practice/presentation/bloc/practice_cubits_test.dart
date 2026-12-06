import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/usecases/clear_mistake.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_mistake_exercises.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_practice_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/review_word.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_vocabulary.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/mistakes_review_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_hub_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/practice_session_cubit.dart';
import 'package:lingo_leap/features/practice/presentation/bloc/vocabulary_cubit.dart';
import 'package:lingo_leap/features/progress/domain/usecases/earn_practice_heart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../lesson/lesson_fixtures.dart';

class _MockWatchOverview extends Mock implements WatchPracticeOverview {}

class _MockGetPracticeWords extends Mock implements GetPracticeWords {}

class _MockReviewWord extends Mock implements ReviewWord {}

class _MockEarnPracticeHeart extends Mock implements EarnPracticeHeart {}

class _MockTts extends Mock implements TextToSpeechService {}

class _MockGetMistakes extends Mock implements GetMistakeExercises {}

class _MockClearMistake extends Mock implements ClearMistake {}

class _MockWatchVocabulary extends Mock implements WatchVocabulary {}

void main() {
  final sampleWord = LearnedWord(
    id: 'es_en_hola',
    courseId: 'es_en',
    target: 'Hola',
    native: 'Hello',
    strength: 0.25,
    ease: 2.5,
    intervalDays: 1,
    repetitions: 0,
    dueAt: DateTime.utc(2026, 3, 10),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ReviewWordParams(wordId: 'w', quality: 5));
  });

  blocTest<PracticeHubCubit, PracticeHubState>(
    'PracticeHubCubit emits success when overview has learned words',
    build: () {
      final watch = _MockWatchOverview();
      when(() => watch(any())).thenAnswer(
        (_) => Stream.value(
          const Ok(
            PracticeOverview(
              dueWordsCount: 2,
              totalWordsCount: 5,
              mistakesCount: 1,
            ),
          ),
        ),
      );
      return PracticeHubCubit(watch);
    },
    act: (cubit) => cubit.start(),
    expect: () => [
      const PracticeHubState(status: PracticeHubStatus.loading),
      const PracticeHubState(
        status: PracticeHubStatus.success,
        overview: PracticeOverview(
          dueWordsCount: 2,
          totalWordsCount: 5,
          mistakesCount: 1,
        ),
      ),
    ],
  );

  blocTest<PracticeSessionCubit, PracticeSessionState>(
    'PracticeSessionCubit reviews word, awards practice heart and completes',
    build: () {
      final getWords = _MockGetPracticeWords();
      final reviewWord = _MockReviewWord();
      final earnHeart = _MockEarnPracticeHeart();
      final tts = _MockTts();
      when(() => getWords(any())).thenAnswer((_) async => Ok([sampleWord]));
      when(() => reviewWord(any())).thenAnswer((_) async => Ok(sampleWord));
      when(() => earnHeart(any())).thenAnswer((_) async => const Ok(5));
      when(() => tts.stop()).thenAnswer((_) async {});
      return PracticeSessionCubit(getWords, reviewWord, earnHeart, tts);
    },
    act: (cubit) async {
      await cubit.start();
      cubit.reveal();
      await cubit.rateCurrent(quality: 5);
    },
    verify: (cubit) {
      expect(cubit.state.status, PracticeSessionStatus.completed);
    },
  );

  blocTest<MistakesReviewCubit, MistakesReviewState>(
    'MistakesReviewCubit clears mistake on correct answer and completes',
    build: () {
      final getMistakes = _MockGetMistakes();
      final clearMistake = _MockClearMistake();
      when(() => getMistakes(any()))
          .thenAnswer((_) async => const Ok([typeTranslateExercise]));
      when(() => clearMistake(any()))
          .thenAnswer((_) async => const Ok<void>(null));
      return MistakesReviewCubit(
        getMistakes,
        clearMistake,
        const AnswerChecker(),
      );
    },
    act: (cubit) async {
      await cubit.start();
      cubit.updateInput('Hola que tal');
      await cubit.submit();
      cubit.next();
    },
    verify: (cubit) {
      expect(cubit.state.status, MistakesReviewStatus.completed);
    },
  );

  blocTest<VocabularyCubit, VocabularyState>(
    'VocabularyCubit filters learned words by search query',
    build: () {
      final watch = _MockWatchVocabulary();
      final tts = _MockTts();
      when(() => watch(any()))
          .thenAnswer((_) => Stream.value(Ok([sampleWord])));
      when(() => tts.stop()).thenAnswer((_) async {});
      return VocabularyCubit(watch, tts);
    },
    act: (cubit) async {
      cubit.start();
      await Future<void>.delayed(Duration.zero);
      cubit.updateQuery('hel');
    },
    verify: (cubit) {
      expect(cubit.state.filteredWords, [sampleWord]);
    },
  );
}

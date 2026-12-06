import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/speech_recognition_service.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/disable_speaking_temporarily.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_state.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_xp_breakdown.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/consume_heart.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/record_lesson_reward.dart';
import 'package:mocktail/mocktail.dart';

import '../../lesson_fixtures.dart';

class _MockLoadLesson extends Mock implements LoadLesson {}

class _MockMarkLessonStarted extends Mock implements MarkLessonStarted {}

class _MockCompleteLesson extends Mock implements CompleteLesson {}

class _MockDisableSpeakingTemporarily extends Mock
    implements DisableSpeakingTemporarily {}

class _MockGetUserProgress extends Mock implements GetUserProgress {}

class _MockConsumeHeart extends Mock implements ConsumeHeart {}

class _MockRecordLessonReward extends Mock implements RecordLessonReward {}

class _MockTextToSpeechService extends Mock implements TextToSpeechService {}

class _MockSpeechRecognitionService extends Mock
    implements SpeechRecognitionService {}

class _StepClock implements Clock {
  _StepClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

void main() {
  late LoadLesson loadLesson;
  late MarkLessonStarted markLessonStarted;
  late CompleteLesson completeLesson;
  late DisableSpeakingTemporarily disableSpeakingTemporarily;
  late GetUserProgress getUserProgress;
  late ConsumeHeart consumeHeart;
  late RecordLessonReward recordLessonReward;
  late TextToSpeechService ttsService;
  late SpeechRecognitionService speechService;
  late _StepClock clock;

  const defaultProgress = UserProgress(
    totalXp: 0,
    dailyGoalXp: 20,
    todayXp: 0,
    gems: 0,
    hearts: 5,
    heartsLastRegenAt: null,
    streakCurrent: 0,
    streakLongest: 0,
    streakLastActiveDate: null,
    streakFreezes: 0,
  );

  const sampleReward = LessonRewardResult(
    xpBreakdown: LessonXpBreakdown(
      exerciseXp: 6,
      completionBonus: 10,
      perfectBonus: 5,
      comboBonus: 2,
      gemsEarned: 10,
    ),
    dailyGoalMetNow: true,
    streakAfter: 1,
    todayXpAfter: 23,
    dailyGoalXp: 20,
  );

  setUpAll(() {
    registerFallbackValue(
      const LessonProgressParams(lessonId: 'l', courseId: 'c'),
    );
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const RecordLessonRewardParams(
        exercisesCompleted: 1,
        mistakes: 0,
        maxCombo: 1,
        isCheckpoint: false,
      ),
    );
  });

  setUp(() {
    loadLesson = _MockLoadLesson();
    markLessonStarted = _MockMarkLessonStarted();
    completeLesson = _MockCompleteLesson();
    disableSpeakingTemporarily = _MockDisableSpeakingTemporarily();
    getUserProgress = _MockGetUserProgress();
    consumeHeart = _MockConsumeHeart();
    recordLessonReward = _MockRecordLessonReward();
    ttsService = _MockTextToSpeechService();
    speechService = _MockSpeechRecognitionService();
    clock = _StepClock(DateTime.utc(2026, 3, 1, 12));

    when(() => markLessonStarted(any()))
        .thenAnswer((_) async => const Ok<void>(null));
    when(() => completeLesson(any())).thenAnswer((_) async => const Ok(true));
    when(() => disableSpeakingTemporarily(any()))
        .thenAnswer((_) async => const Ok<void>(null));
    when(() => getUserProgress(any()))
        .thenAnswer((_) async => const Ok(defaultProgress));
    when(() => consumeHeart(any())).thenAnswer((_) async => const Ok(4));
    when(() => recordLessonReward(any()))
        .thenAnswer((_) async => const Ok(sampleReward));
    when(
      () => ttsService.speak(
        any(),
        languageCode: any(named: 'languageCode'),
        slow: any(named: 'slow'),
      ),
    ).thenAnswer((_) async {});
    when(() => ttsService.stop()).thenAnswer((_) async {});
    when(() => speechService.isListening).thenReturn(false);
    when(() => speechService.stopListening()).thenAnswer((_) async {});
  });

  LessonBloc buildBloc() => LessonBloc(
    loadLesson,
    markLessonStarted,
    completeLesson,
    disableSpeakingTemporarily,
    getUserProgress,
    consumeHeart,
    recordLessonReward,
    const AnswerChecker(),
    ttsService,
    speechService,
    clock,
  );

  blocTest<LessonBloc, LessonState>(
    'emits loading then failure when LoadLesson fails, and recovers on retry',
    build: () {
      var calls = 0;
      when(() => loadLesson('es_en.u1.l1')).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          return const Err(CacheFailure('Failed to read'));
        }
        return Ok(sampleLessonContent(exercises: [mcqExercise]));
      });
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LessonRetried());
    },
    expect: () => [
      isA<LessonState>().having((s) => s.phase, 'phase', LessonPhase.loading),
      isA<LessonState>()
          .having((s) => s.phase, 'phase', LessonPhase.failure)
          .having((s) => s.failure?.message, 'message', 'Failed to read'),
      isA<LessonState>().having((s) => s.phase, 'phase', LessonPhase.loading),
      isA<LessonState>()
          .having((s) => s.phase, 'phase', LessonPhase.answering)
          .having((s) => s.currentExercise, 'current', mcqExercise),
    ],
  );

  blocTest<LessonBloc, LessonState>(
    'emits empty phase when lesson has no supported exercises',
    build: () {
      when(
        () => loadLesson('es_en.u1.l1'),
      ).thenAnswer((_) async => Ok(sampleLessonContent(exercises: const [])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LessonStarted('es_en.u1.l1')),
    expect: () => [
      isA<LessonState>().having((s) => s.phase, 'phase', LessonPhase.loading),
      isA<LessonState>().having((s) => s.phase, 'phase', LessonPhase.empty),
    ],
  );

  blocTest<LessonBloc, LessonState>(
    'plays MCQ -> WordBank -> MatchPairs and completes lesson',
    build: () {
      when(() => loadLesson('es_en.u1.l1'))
          .thenAnswer((_) async => Ok(sampleLessonContent()));
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      // 1. MCQ correct
      bloc.add(const McqOptionSelected('la mujer'));
      bloc.add(const AnswerSubmitted());
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // 2. WordBank: tap buenos(1), días(4), Ana(2)
      bloc.add(const WordBankTileTapped(1));
      bloc.add(const WordBankTileTapped(4));
      bloc.add(const WordBankTileTapped(2));
      bloc.add(const AnswerSubmitted());
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // 3. MatchPairs: match all 3 pairs
      bloc.add(const MatchTileTapped(isTarget: true, value: 'Hola'));
      bloc.add(const MatchTileTapped(isTarget: false, value: 'Hello'));
      bloc.add(const MatchTileTapped(isTarget: true, value: 'Adiós'));
      bloc.add(const MatchTileTapped(isTarget: false, value: 'Goodbye'));
      bloc.add(const MatchTileTapped(isTarget: true, value: 'Gracias'));
      bloc.add(const MatchTileTapped(isTarget: false, value: 'Thank you'));
      clock.current = DateTime.utc(2026, 3, 1, 12, 1, 15);
      bloc.add(const ContinuePressed());
    },
    verify: (bloc) {
      expect(bloc.state.phase, LessonPhase.completed);
      expect(bloc.state.hearts, 5);
      expect(bloc.state.mistakes, 0);
      expect(bloc.state.accuracyPercent, 100);
      expect(bloc.state.isFirstCompletedLesson, isTrue);
      expect(bloc.state.elapsed, const Duration(minutes: 1, seconds: 15));
      verify(
        () => completeLesson(
          const LessonProgressParams(
            lessonId: 'es_en.u1.l1',
            courseId: 'es_en',
          ),
        ),
      ).called(1);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'wrong answer deducts heart, resets combo, and re-queues exercise at end',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async =>
            Ok(sampleLessonContent(exercises: [mcqExercise, wordBankExercise])),
      );
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      // Wrong MCQ
      bloc.add(const McqOptionSelected('el hombre'));
      bloc.add(const AnswerSubmitted());
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // Correct WordBank (accepted alternate order: Ana, buenos días)
      bloc.add(const WordBankTileTapped(2)); // Ana
      bloc.add(const WordBankTileTapped(0)); // hola (mistap)
      bloc.add(const WordBankSelectedRemoved(1)); // remove hola
      bloc.add(const WordBankTileTapped(1)); // buenos
      bloc.add(const WordBankTileTapped(4)); // días
      bloc.add(const AnswerSubmitted());
      bloc.add(const ContinuePressed());
    },
    verify: (bloc) {
      expect(bloc.state.phase, LessonPhase.answering);
      expect(bloc.state.currentExercise, mcqExercise);
      expect(bloc.state.queue.isCurrentRetry, isTrue);
      expect(bloc.state.hearts, 4);
      expect(bloc.state.mistakes, 1);
      expect(bloc.state.progress, 0.5);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'losing all 5 hearts transitions to outOfHearts and restart resets session',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(sampleLessonContent(exercises: [mcqExercise])),
      );
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      for (var i = 0; i < 5; i++) {
        bloc.add(const McqOptionSelected('el hombre'));
        bloc.add(const AnswerSubmitted());
        bloc.add(const ContinuePressed());
        await Future<void>.delayed(Duration.zero);
      }
      expect(bloc.state.phase, LessonPhase.outOfHearts);
      expect(bloc.state.hearts, 0);

      bloc.add(const LessonRestarted());
    },
    verify: (bloc) {
      expect(bloc.state.phase, LessonPhase.answering);
      expect(bloc.state.hearts, 5);
      expect(bloc.state.mistakes, 0);
      expect(bloc.state.currentExercise, mcqExercise);
      expect(bloc.state.queue.isCurrentRetry, isFalse);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'match pairs mismatch deducts a heart and clears mismatch on event',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(sampleLessonContent(exercises: [matchPairsExercise])),
      );
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const MatchTileTapped(isTarget: true, value: 'Hola'));
      bloc.add(const MatchTileTapped(isTarget: false, value: 'Goodbye'));
      await Future<void>.delayed(Duration.zero);
      expect(
        bloc.state.answer,
        const MatchPairsAnswer(
          mismatchTarget: 'Hola',
          mismatchNative: 'Goodbye',
        ),
      );
      expect(bloc.state.hearts, 4);

      bloc.add(const MatchMismatchCleared());
    },
    verify: (bloc) {
      expect(bloc.state.answer, const MatchPairsAnswer());
      expect(bloc.state.hearts, 4);
      expect(bloc.state.mistakes, 1);
      expect(
        bloc.state.lastResult,
        isNot(const AnswerResult(correct: true, typo: false, expected: '')),
      );
    },
  );

  blocTest<LessonBloc, LessonState>(
    'plays FillBlank, TypeTranslate, ListenTap and ListenType exercises',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(
          sampleLessonContent(
            exercises: [
              fillBlankExercise,
              typeTranslateExercise,
              listenTapExercise,
              listenTypeExercise,
            ],
          ),
        ),
      );
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      // 1. Fill blank
      bloc.add(const FillBlankOptionSelected('Buenos'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.canCheck, isTrue);
      bloc.add(const AnswerSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.lastResult?.correct, isTrue);
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // 2. Type translate (lenient accent/punctuation + accepted answer)
      bloc.add(const TextAnswerChanged('hola como estas'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AnswerSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.lastResult?.correct, isTrue);
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // 3. Listen & tap (auto-plays TTS, supports slow replay)
      bloc.add(const AudioRequested(slow: true));
      bloc.add(const WordBankTileTapped(0)); // buenas
      bloc.add(const WordBankTileTapped(1)); // tardes
      bloc.add(const WordBankTileTapped(2)); // qué
      bloc.add(const WordBankTileTapped(4)); // tal
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AnswerSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.lastResult?.correct, isTrue);
      bloc.add(const ContinuePressed());
      await Future<void>.delayed(Duration.zero);

      // 4. Listen & type
      bloc.add(const TextAnswerChanged('muchas gracias'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AnswerSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.lastResult?.correct, isTrue);
      bloc.add(const ContinuePressed());
    },
    verify: (bloc) {
      expect(bloc.state.phase, LessonPhase.completed);
      verify(() => ttsService.speak(listenTapExercise.answer, slow: false))
          .called(1);
      verify(() => ttsService.speak(listenTapExercise.answer, slow: true))
          .called(1);
      verify(() => ttsService.speak(listenTypeExercise.answer, slow: false))
          .called(1);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'SpeakExercise records transcript via STT and evaluates similarity',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(sampleLessonContent(exercises: [speakExercise])),
      );
      when(
        () => speechService.startListening(
          onResult: any(named: 'onResult'),
          onError: any(named: 'onError'),
          onDone: any(named: 'onDone'),
          localeId: any(named: 'localeId'),
        ),
      ).thenAnswer((invocation) async {
        final onResult =
            invocation.namedArguments[#onResult] as SpeechResultCallback;
        onResult('buenos dias', true);
        return true;
      });
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const SpeakListenToggled());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.answer, const TextInputAnswer('buenos dias'));
      expect(bloc.state.isListening, isFalse);

      bloc.add(const AnswerSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.lastResult?.correct, isTrue);
      bloc.add(const ContinuePressed());
    },
    verify: (bloc) {
      expect(bloc.state.phase, LessonPhase.completed);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'SpeakExercise shows unavailable notice when STT fails to initialize',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(sampleLessonContent(exercises: [speakExercise])),
      );
      when(
        () => speechService.startListening(
          onResult: any(named: 'onResult'),
          onError: any(named: 'onError'),
          onDone: any(named: 'onDone'),
          localeId: any(named: 'localeId'),
        ),
      ).thenAnswer((_) async => false);
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SpeakListenToggled());
    },
    verify: (bloc) {
      expect(bloc.state.isListening, isFalse);
      expect(bloc.state.speechUnavailable, isTrue);
    },
  );

  blocTest<LessonBloc, LessonState>(
    'SpeakSkipped disables speaking for 1 hour and skips remaining speak exercises',
    build: () {
      when(() => loadLesson('es_en.u1.l1')).thenAnswer(
        (_) async => Ok(
          sampleLessonContent(
            exercises: [speakExercise, fillBlankExercise, speakExercise],
          ),
        ),
      );
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LessonStarted('es_en.u1.l1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SpeakSkipped());
    },
    verify: (bloc) {
      verify(() => disableSpeakingTemporarily(any())).called(1);
      expect(bloc.state.currentExercise, fillBlankExercise);
      expect(bloc.state.queue.items, [fillBlankExercise]);
      expect(bloc.state.hearts, 5);
    },
  );
}

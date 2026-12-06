import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/constants/app_constants.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/speech_recognition_service.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/lesson/domain/services/lesson_queue.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/disable_speaking_temporarily.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_state.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/services/lesson_word_extractor.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_learned_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/record_mistake.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';
import 'package:lingo_leap/features/progress/domain/entities/record_lesson_reward_params.dart';
import 'package:lingo_leap/features/progress/domain/usecases/consume_heart.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/record_lesson_reward.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  LessonBloc(
    this._loadLesson,
    this._markLessonStarted,
    this._completeLesson,
    this._disableSpeakingTemporarily,
    this._getUserProgress,
    this._consumeHeart,
    this._recordLessonReward,
    this._answerChecker,
    this._ttsService,
    this._speechService,
    this._clock, [
    this._recordMistake,
    this._recordLearnedWords,
    this._wordExtractor = const LessonWordExtractor(),
  ]) : super(const LessonState()) {
    on<LessonStarted>(_onStarted, transformer: restartable());
    on<LessonRetried>(_onRetried, transformer: restartable());
    on<McqOptionSelected>(_onMcqOptionSelected);
    on<FillBlankOptionSelected>(_onFillBlankOptionSelected);
    on<TextAnswerChanged>(_onTextAnswerChanged);
    on<WordBankTileTapped>(_onWordBankTileTapped);
    on<WordBankSelectedRemoved>(_onWordBankSelectedRemoved);
    on<MatchTileTapped>(_onMatchTileTapped);
    on<MatchMismatchCleared>(_onMatchMismatchCleared);
    on<AudioRequested>(_onAudioRequested);
    on<SpeakListenToggled>(_onSpeakListenToggled);
    on<SpeakTranscriptUpdated>(_onSpeakTranscriptUpdated);
    on<SpeakListeningStopped>(_onSpeakListeningStopped);
    on<SpeakSkipped>(_onSpeakSkipped, transformer: droppable());
    on<AnswerSubmitted>(_onAnswerSubmitted, transformer: droppable());
    on<ContinuePressed>(_onContinuePressed, transformer: droppable());
    on<LessonRestarted>(_onRestarted, transformer: droppable());
  }

  final LoadLesson _loadLesson;
  final MarkLessonStarted _markLessonStarted;
  final CompleteLesson _completeLesson;
  final DisableSpeakingTemporarily _disableSpeakingTemporarily;
  final GetUserProgress _getUserProgress;
  final ConsumeHeart _consumeHeart;
  final RecordLessonReward _recordLessonReward;
  final AnswerChecker _answerChecker;
  final TextToSpeechService _ttsService;
  final SpeechRecognitionService _speechService;
  final Clock _clock;
  final RecordMistake? _recordMistake;
  final RecordLearnedWords? _recordLearnedWords;
  final LessonWordExtractor _wordExtractor;

  Future<void> _onStarted(
    LessonStarted event,
    Emitter<LessonState> emit,
  ) async {
    await _load(event.lessonId, emit);
  }

  Future<void> _onRetried(
    LessonRetried event,
    Emitter<LessonState> emit,
  ) async {
    if (state.lessonId.isEmpty) return;
    await _load(state.lessonId, emit);
  }

  Future<void> _load(String lessonId, Emitter<LessonState> emit) async {
    await _stopAudioAndSpeech();
    emit(LessonState(lessonId: lessonId, phase: LessonPhase.loading));
    final result = await _loadLesson(lessonId);
    switch (result) {
      case Err(:final failure):
        emit(state.copyWith(phase: LessonPhase.failure, failure: failure));
      case Ok(:final value):
        if (value.exercises.isEmpty) {
          emit(
            state.copyWith(
              phase: LessonPhase.empty,
              content: value,
              failure: null,
            ),
          );
          return;
        }
        final startedResult = await _markLessonStarted(
          LessonProgressParams(
            lessonId: value.lesson.id,
            courseId: value.courseId,
          ),
        );
        if (startedResult case Err(:final failure)) {
          AppLogger.warning(
            'Could not record lesson start: ${failure.message}',
          );
        }
        final progressResult = await _getUserProgress(const NoParams());
        final startingHearts = switch (progressResult) {
          Ok(:final value) => value.hearts,
          Err() => AppConstants.startingHearts,
        };
        final queue = LessonQueue.fromExercises(value.exercises);
        if (startingHearts <= 0) {
          emit(
            LessonState(
              lessonId: lessonId,
              phase: LessonPhase.outOfHearts,
              content: value,
              queue: queue,
              hearts: 0,
            ),
          );
          return;
        }
        emit(
          LessonState(
            lessonId: lessonId,
            phase: LessonPhase.answering,
            content: value,
            queue: queue,
            hearts: startingHearts,
            startedAt: _clock.now(),
            answer: _initialAnswerFor(queue.current),
          ),
        );
        _speakIfListenExercise(queue.current);
    }
  }

  void _onMcqOptionSelected(
    McqOptionSelected event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! McqImageExercise) {
      return;
    }
    emit(state.copyWith(answer: SingleChoiceAnswer(event.optionText)));
  }

  void _onFillBlankOptionSelected(
    FillBlankOptionSelected event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! FillBlankExercise) {
      return;
    }
    emit(state.copyWith(answer: SingleChoiceAnswer(event.optionText)));
  }

  void _onTextAnswerChanged(
    TextAnswerChanged event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering) return;
    final exercise = state.currentExercise;
    if (exercise is! TypeTranslateExercise && exercise is! ListenTypeExercise) {
      return;
    }
    emit(state.copyWith(answer: TextInputAnswer(event.text)));
  }

  void _onWordBankTileTapped(
    WordBankTileTapped event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering) return;
    final tiles = _tilesFor(state.currentExercise);
    if (tiles == null) return;
    if (event.tileIndex < 0 || event.tileIndex >= tiles.length) return;

    final current = state.answer is WordBankAnswer
        ? (state.answer as WordBankAnswer).selectedIndices
        : const <int>[];
    final next = List<int>.of(current);
    if (next.contains(event.tileIndex)) {
      next.remove(event.tileIndex);
    } else {
      next.add(event.tileIndex);
    }
    emit(state.copyWith(answer: WordBankAnswer(List.unmodifiable(next))));
  }

  void _onWordBankSelectedRemoved(
    WordBankSelectedRemoved event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering) return;
    if (_tilesFor(state.currentExercise) == null) return;
    if (state.answer is! WordBankAnswer) return;
    final current = (state.answer as WordBankAnswer).selectedIndices;
    if (event.answerPosition < 0 || event.answerPosition >= current.length) {
      return;
    }
    final next = List<int>.of(current)..removeAt(event.answerPosition);
    emit(state.copyWith(answer: WordBankAnswer(List.unmodifiable(next))));
  }

  void _onMatchTileTapped(MatchTileTapped event, Emitter<LessonState> emit) {
    if (state.phase != LessonPhase.answering) return;
    final exercise = state.currentExercise;
    if (exercise is! MatchPairsExercise) return;

    final current = state.answer is MatchPairsAnswer
        ? state.answer as MatchPairsAnswer
        : const MatchPairsAnswer();

    if (event.isTarget) {
      if (current.matchedTargets.contains(event.value)) return;
      if (current.selectedTarget == event.value) {
        emit(
          state.copyWith(
            answer: MatchPairsAnswer(
              matchedTargets: current.matchedTargets,
              selectedNative: current.selectedNative,
            ),
          ),
        );
        return;
      }
      final nextTarget = event.value;
      final selectedNative = current.selectedNative;
      if (selectedNative == null) {
        emit(
          state.copyWith(
            answer: MatchPairsAnswer(
              matchedTargets: current.matchedTargets,
              selectedTarget: nextTarget,
            ),
          ),
        );
        return;
      }
      _evaluateMatchPair(
        exercise: exercise,
        matchedTargets: current.matchedTargets,
        target: nextTarget,
        native: selectedNative,
        emit: emit,
      );
    } else {
      final alreadyMatchedNative = exercise.pairs.any(
        (pair) =>
            pair.native == event.value &&
            current.matchedTargets.contains(pair.target),
      );
      if (alreadyMatchedNative) return;
      if (current.selectedNative == event.value) {
        emit(
          state.copyWith(
            answer: MatchPairsAnswer(
              matchedTargets: current.matchedTargets,
              selectedTarget: current.selectedTarget,
            ),
          ),
        );
        return;
      }
      final nextNative = event.value;
      final selectedTarget = current.selectedTarget;
      if (selectedTarget == null) {
        emit(
          state.copyWith(
            answer: MatchPairsAnswer(
              matchedTargets: current.matchedTargets,
              selectedNative: nextNative,
            ),
          ),
        );
        return;
      }
      _evaluateMatchPair(
        exercise: exercise,
        matchedTargets: current.matchedTargets,
        target: selectedTarget,
        native: nextNative,
        emit: emit,
      );
    }
  }

  void _evaluateMatchPair({
    required MatchPairsExercise exercise,
    required Set<String> matchedTargets,
    required String target,
    required String native,
    required Emitter<LessonState> emit,
  }) {
    final isMatch = exercise.pairs.any(
      (pair) => pair.target == target && pair.native == native,
    );
    if (isMatch) {
      final updatedMatched = Set<String>.unmodifiable({
        ...matchedTargets,
        target,
      });
      final nextCombo = state.combo + 1;
      final nextMaxCombo = nextCombo > state.maxCombo
          ? nextCombo
          : state.maxCombo;
      final allMatched = updatedMatched.length >= exercise.pairs.length;
      emit(
        state.copyWith(
          combo: nextCombo,
          maxCombo: nextMaxCombo,
          answer: MatchPairsAnswer(matchedTargets: updatedMatched),
          phase: allMatched ? LessonPhase.feedback : LessonPhase.answering,
          lastResult: allMatched
              ? const AnswerResult(correct: true, typo: false, expected: '')
              : null,
        ),
      );
      return;
    }

    final remainingHearts = state.hearts > 0 ? state.hearts - 1 : 0;
    final nextMistakes = state.mistakes + 1;
    unawaited(_consumeHeart(const NoParams()));
    _trackMistake(exercise.id);
    emit(
      state.copyWith(
        hearts: remainingHearts,
        combo: 0,
        mistakes: nextMistakes,
        phase: remainingHearts == 0
            ? LessonPhase.outOfHearts
            : LessonPhase.answering,
        answer: MatchPairsAnswer(
          matchedTargets: matchedTargets,
          mismatchTarget: target,
          mismatchNative: native,
        ),
      ),
    );
  }

  void _onMatchMismatchCleared(
    MatchMismatchCleared event,
    Emitter<LessonState> emit,
  ) {
    if (state.answer is! MatchPairsAnswer) return;
    final current = state.answer as MatchPairsAnswer;
    if (!current.hasMismatch) return;
    emit(
      state.copyWith(
        answer: MatchPairsAnswer(
          matchedTargets: current.matchedTargets,
          selectedTarget: current.selectedTarget,
          selectedNative: current.selectedNative,
        ),
      ),
    );
  }

  Future<void> _onAudioRequested(
    AudioRequested event,
    Emitter<LessonState> emit,
  ) async {
    final text = _audioTextFor(state.currentExercise);
    if (text == null) return;
    await _ttsService.speak(text, slow: event.slow);
  }

  Future<void> _onSpeakListenToggled(
    SpeakListenToggled event,
    Emitter<LessonState> emit,
  ) async {
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! SpeakExercise) {
      return;
    }

    if (state.isListening) {
      await _speechService.stopListening();
      emit(state.copyWith(isListening: false));
      return;
    }

    await _ttsService.stop();
    emit(state.copyWith(isListening: true, speechUnavailable: false));

    final started = await _speechService.startListening(
      onResult: (transcript, isFinal) {
        if (!isClosed) {
          add(SpeakTranscriptUpdated(transcript));
          if (isFinal) {
            add(const SpeakListeningStopped());
          }
        }
      },
      onError: (_) {
        if (!isClosed) {
          add(const SpeakListeningStopped(hadError: true));
        }
      },
      onDone: () {
        if (!isClosed) {
          add(const SpeakListeningStopped());
        }
      },
    );

    if (!started) {
      emit(state.copyWith(isListening: false, speechUnavailable: true));
    }
  }

  void _onSpeakTranscriptUpdated(
    SpeakTranscriptUpdated event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! SpeakExercise) {
      return;
    }
    emit(
      state.copyWith(
        answer: TextInputAnswer(event.transcript),
        speechUnavailable: false,
      ),
    );
  }

  void _onSpeakListeningStopped(
    SpeakListeningStopped event,
    Emitter<LessonState> emit,
  ) {
    if (!state.isListening && !event.hadError) return;
    emit(
      state.copyWith(
        isListening: false,
        speechUnavailable: event.hadError ? true : state.speechUnavailable,
      ),
    );
  }

  Future<void> _onSpeakSkipped(
    SpeakSkipped event,
    Emitter<LessonState> emit,
  ) async {
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! SpeakExercise) {
      return;
    }
    await _stopAudioAndSpeech();

    final disableResult = await _disableSpeakingTemporarily(const NoParams());
    if (disableResult case Err(:final failure)) {
      AppLogger.warning(
        'Could not persist speaking skip preference: ${failure.message}',
      );
    }

    final nextQueue = state.queue.skipSpeakingExercises();
    if (nextQueue.isComplete) {
      await _finishLesson(nextQueue, emit);
      return;
    }

    emit(
      state.copyWith(
        phase: LessonPhase.answering,
        queue: nextQueue,
        answer: _initialAnswerFor(nextQueue.current),
        lastResult: null,
        isListening: false,
        speechUnavailable: false,
      ),
    );
    _speakIfListenExercise(nextQueue.current);
  }

  void _onAnswerSubmitted(AnswerSubmitted event, Emitter<LessonState> emit) {
    if (!state.canCheck) return;
    final exercise = state.currentExercise;
    if (exercise == null) return;

    unawaited(_stopAudioAndSpeech());

    final AnswerResult result;
    switch (exercise) {
      case McqImageExercise():
        final selected = (state.answer as SingleChoiceAnswer).selectedOption;
        result = _answerChecker.check(
          input: selected,
          expected: exercise.answer,
        );
      case FillBlankExercise():
        final selected = (state.answer as SingleChoiceAnswer).selectedOption;
        result = _answerChecker.check(
          input: selected,
          expected: exercise.answer,
        );
      case WordBankExercise():
        final indices = (state.answer as WordBankAnswer).selectedIndices;
        final assembled = indices.map((i) => exercise.tiles[i]).join(' ');
        result = _answerChecker.check(
          input: assembled,
          expected: exercise.answer,
          acceptedAnswers: exercise.acceptedAnswers,
        );
      case ListenTapExercise():
        final indices = (state.answer as WordBankAnswer).selectedIndices;
        final assembled = indices.map((i) => exercise.tiles[i]).join(' ');
        result = _answerChecker.check(
          input: assembled,
          expected: exercise.answer,
        );
      case TypeTranslateExercise():
        final typed = (state.answer as TextInputAnswer).text;
        result = _answerChecker.check(
          input: typed,
          expected: exercise.answer,
          acceptedAnswers: exercise.acceptedAnswers,
        );
      case ListenTypeExercise():
        final typed = (state.answer as TextInputAnswer).text;
        result = _answerChecker.check(
          input: typed,
          expected: exercise.answer,
          acceptedAnswers: exercise.acceptedAnswers,
        );
      case SpeakExercise():
        final transcript = (state.answer as TextInputAnswer).text;
        result = _answerChecker.checkSpeech(
          transcript: transcript,
          expected: exercise.answer,
        );
      case MatchPairsExercise():
        return;
    }

    if (result.correct) {
      final nextCombo = state.combo + 1;
      final nextMaxCombo = nextCombo > state.maxCombo
          ? nextCombo
          : state.maxCombo;
      emit(
        state.copyWith(
          phase: LessonPhase.feedback,
          combo: nextCombo,
          maxCombo: nextMaxCombo,
          lastResult: result,
          isListening: false,
        ),
      );
    } else {
      final remainingHearts = state.hearts > 0 ? state.hearts - 1 : 0;
      unawaited(_consumeHeart(const NoParams()));
      _trackMistake(exercise.id);
      emit(
        state.copyWith(
          phase: LessonPhase.feedback,
          hearts: remainingHearts,
          combo: 0,
          mistakes: state.mistakes + 1,
          lastResult: result,
          isListening: false,
        ),
      );
    }
  }

  Future<void> _onContinuePressed(
    ContinuePressed event,
    Emitter<LessonState> emit,
  ) async {
    if (state.phase != LessonPhase.feedback) return;
    unawaited(_stopAudioAndSpeech());

    if (state.hearts <= 0) {
      emit(state.copyWith(phase: LessonPhase.outOfHearts));
      return;
    }

    final result = state.lastResult;
    final nextQueue = (result?.correct ?? false)
        ? state.queue.markCorrect()
        : state.queue.markWrong();

    if (nextQueue.isComplete) {
      await _finishLesson(nextQueue, emit);
      return;
    }

    emit(
      state.copyWith(
        phase: LessonPhase.answering,
        queue: nextQueue,
        answer: _initialAnswerFor(nextQueue.current),
        lastResult: null,
        isListening: false,
        speechUnavailable: false,
      ),
    );
    _speakIfListenExercise(nextQueue.current);
  }

  Future<void> _finishLesson(
    LessonQueue nextQueue,
    Emitter<LessonState> emit,
  ) async {
    final content = state.content;
    var isFirstLesson = false;
    LessonRewardResult? reward;
    if (content != null) {
      final saveResult = await _completeLesson(
        LessonProgressParams(
          lessonId: content.lesson.id,
          courseId: content.courseId,
        ),
      );
      switch (saveResult) {
        case Ok(:final value):
          isFirstLesson = value;
        case Err(:final failure):
          AppLogger.warning(
            'Could not record lesson completion: ${failure.message}',
          );
      }
      final rewardResult = await _recordLessonReward(
        RecordLessonRewardParams(
          exercisesCompleted: nextQueue.completedCount,
          mistakes: state.mistakes,
          maxCombo: state.maxCombo,
          isCheckpoint: content.lesson.kind == LessonKind.checkpoint,
        ),
      );
      switch (rewardResult) {
        case Ok(:final value):
          reward = value;
        case Err(:final failure):
          AppLogger.warning(
            'Could not record lesson rewards: ${failure.message}',
          );
      }
      final words = _wordExtractor.extract(content.exercises);
      if (words.isNotEmpty && _recordLearnedWords != null) {
        unawaited(
          _recordLearnedWords(
            RecordLearnedWordsParams(courseId: content.courseId, words: words),
          ),
        );
      }
    }
    final startedAt = state.startedAt ?? _clock.now();
    final elapsed = _clock.now().difference(startedAt);
    emit(
      state.copyWith(
        phase: LessonPhase.completed,
        queue: nextQueue,
        lastResult: null,
        isFirstCompletedLesson: isFirstLesson,
        elapsed: elapsed.isNegative ? Duration.zero : elapsed,
        reward: reward,
        isListening: false,
        speechUnavailable: false,
      ),
    );
  }

  void _onRestarted(LessonRestarted event, Emitter<LessonState> emit) {
    unawaited(_stopAudioAndSpeech());
    final content = state.content;
    if (content == null || content.exercises.isEmpty) return;
    final queue = LessonQueue.fromExercises(content.exercises);
    emit(
      LessonState(
        lessonId: state.lessonId,
        phase: LessonPhase.answering,
        content: content,
        queue: queue,
        hearts: AppConstants.startingHearts,
        startedAt: _clock.now(),
        answer: _initialAnswerFor(queue.current),
      ),
    );
    _speakIfListenExercise(queue.current);
  }

  @override
  Future<void> close() async {
    await _stopAudioAndSpeech();
    return super.close();
  }

  Future<void> _stopAudioAndSpeech() async {
    await _ttsService.stop();
    await _speechService.stopListening();
  }

  void _trackMistake(String exerciseId) {
    final content = state.content;
    final recordMistake = _recordMistake;
    if (content == null || recordMistake == null) return;
    unawaited(
      recordMistake(
        RecordMistakeParams(
          exerciseId: exerciseId,
          lessonId: content.lesson.id,
          courseId: content.courseId,
        ),
      ),
    );
  }

  void _speakIfListenExercise(Exercise? exercise) {
    if (exercise is ListenTapExercise) {
      unawaited(_ttsService.speak(exercise.answer));
    } else if (exercise is ListenTypeExercise) {
      unawaited(_ttsService.speak(exercise.answer));
    }
  }

  List<String>? _tilesFor(Exercise? exercise) {
    return switch (exercise) {
      WordBankExercise(:final tiles) => tiles,
      ListenTapExercise(:final tiles) => tiles,
      _ => null,
    };
  }

  String? _audioTextFor(Exercise? exercise) {
    return switch (exercise) {
      ListenTapExercise(:final answer) => answer,
      ListenTypeExercise(:final answer) => answer,
      SpeakExercise(:final answer) => answer,
      _ => null,
    };
  }

  LessonAnswer _initialAnswerFor(Exercise? exercise) {
    return switch (exercise) {
      MatchPairsExercise() => const MatchPairsAnswer(),
      WordBankExercise() || ListenTapExercise() => const WordBankAnswer([]),
      TypeTranslateExercise() ||
      ListenTypeExercise() ||
      SpeakExercise() => const TextInputAnswer(''),
      McqImageExercise() || FillBlankExercise() || null => const NoAnswer(),
    };
  }
}

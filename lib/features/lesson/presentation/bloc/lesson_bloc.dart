import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/constants/app_constants.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_progress_params.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/lesson/domain/services/lesson_queue.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/complete_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/load_lesson.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/mark_lesson_started.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  LessonBloc(
    this._loadLesson,
    this._markLessonStarted,
    this._completeLesson,
    this._answerChecker,
    this._clock,
  ) : super(const LessonState()) {
    on<LessonStarted>(_onStarted, transformer: restartable());
    on<LessonRetried>(_onRetried, transformer: restartable());
    on<McqOptionSelected>(_onMcqOptionSelected);
    on<WordBankTileTapped>(_onWordBankTileTapped);
    on<WordBankSelectedRemoved>(_onWordBankSelectedRemoved);
    on<MatchTileTapped>(_onMatchTileTapped);
    on<MatchMismatchCleared>(_onMatchMismatchCleared);
    on<AnswerSubmitted>(_onAnswerSubmitted, transformer: droppable());
    on<ContinuePressed>(_onContinuePressed, transformer: droppable());
    on<LessonRestarted>(_onRestarted, transformer: droppable());
  }

  final LoadLesson _loadLesson;
  final MarkLessonStarted _markLessonStarted;
  final CompleteLesson _completeLesson;
  final AnswerChecker _answerChecker;
  final Clock _clock;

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
        final queue = LessonQueue.fromExercises(value.exercises);
        emit(
          LessonState(
            lessonId: lessonId,
            phase: LessonPhase.answering,
            content: value,
            queue: queue,
            hearts: AppConstants.startingHearts,
            startedAt: _clock.now(),
            answer: _initialAnswerFor(queue.current),
          ),
        );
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

  void _onWordBankTileTapped(
    WordBankTileTapped event,
    Emitter<LessonState> emit,
  ) {
    if (state.phase != LessonPhase.answering) return;
    final exercise = state.currentExercise;
    if (exercise is! WordBankExercise) return;
    if (event.tileIndex < 0 || event.tileIndex >= exercise.tiles.length) return;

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
    if (state.phase != LessonPhase.answering ||
        state.currentExercise is! WordBankExercise) {
      return;
    }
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
      final allMatched = updatedMatched.length >= exercise.pairs.length;
      emit(
        state.copyWith(
          combo: nextCombo,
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

  void _onAnswerSubmitted(AnswerSubmitted event, Emitter<LessonState> emit) {
    if (!state.canCheck) return;
    final exercise = state.currentExercise;
    if (exercise == null) return;

    final AnswerResult result;
    switch (exercise) {
      case McqImageExercise():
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
      case MatchPairsExercise():
      case TypeTranslateExercise():
      case ListenTapExercise():
      case ListenTypeExercise():
      case FillBlankExercise():
      case SpeakExercise():
        return;
    }

    if (result.correct) {
      emit(
        state.copyWith(
          phase: LessonPhase.feedback,
          combo: state.combo + 1,
          lastResult: result,
        ),
      );
    } else {
      final remainingHearts = state.hearts > 0 ? state.hearts - 1 : 0;
      emit(
        state.copyWith(
          phase: LessonPhase.feedback,
          hearts: remainingHearts,
          combo: 0,
          mistakes: state.mistakes + 1,
          lastResult: result,
        ),
      );
    }
  }

  Future<void> _onContinuePressed(
    ContinuePressed event,
    Emitter<LessonState> emit,
  ) async {
    if (state.phase != LessonPhase.feedback) return;
    if (state.hearts <= 0) {
      emit(state.copyWith(phase: LessonPhase.outOfHearts));
      return;
    }

    final result = state.lastResult;
    final nextQueue = (result?.correct ?? false)
        ? state.queue.markCorrect()
        : state.queue.markWrong();

    if (nextQueue.isComplete) {
      final content = state.content;
      var isFirstLesson = false;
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
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        phase: LessonPhase.answering,
        queue: nextQueue,
        answer: _initialAnswerFor(nextQueue.current),
        lastResult: null,
      ),
    );
  }

  void _onRestarted(LessonRestarted event, Emitter<LessonState> emit) {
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
  }

  LessonAnswer _initialAnswerFor(Exercise? exercise) {
    if (exercise is MatchPairsExercise) return const MatchPairsAnswer();
    if (exercise is WordBankExercise) return const WordBankAnswer([]);
    return const NoAnswer();
  }
}

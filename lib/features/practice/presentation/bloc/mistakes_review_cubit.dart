import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/services/answer_checker.dart';
import 'package:lingo_leap/features/practice/domain/usecases/clear_mistake.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_mistake_exercises.dart';

enum MistakesReviewStatus {
  loading,
  empty,
  active,
  feedback,
  completed,
  failure,
}

final class MistakesReviewState extends Equatable {
  const MistakesReviewState({
    this.status = MistakesReviewStatus.loading,
    this.exercises = const [],
    this.currentIndex = 0,
    this.input = '',
    this.lastResult,
    this.failure,
  });

  final MistakesReviewStatus status;
  final List<Exercise> exercises;
  final int currentIndex;
  final String input;
  final AnswerResult? lastResult;
  final Failure? failure;

  Exercise? get currentExercise =>
      currentIndex >= 0 && currentIndex < exercises.length
      ? exercises[currentIndex]
      : null;

  double get progress =>
      exercises.isEmpty ? 0 : (currentIndex / exercises.length).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    status,
    exercises,
    currentIndex,
    input,
    lastResult,
    failure,
  ];
}

class MistakesReviewCubit extends Cubit<MistakesReviewState> {
  MistakesReviewCubit(
    this._getMistakes,
    this._clearMistake,
    this._answerChecker,
  ) : super(const MistakesReviewState());

  final GetMistakeExercises _getMistakes;
  final ClearMistake _clearMistake;
  final AnswerChecker _answerChecker;

  Future<void> start({int limit = 10}) async {
    emit(const MistakesReviewState(status: MistakesReviewStatus.loading));
    final result = await _getMistakes(limit);
    if (isClosed) return;
    switch (result) {
      case Err(:final failure):
        emit(
          MistakesReviewState(
            status: MistakesReviewStatus.failure,
            failure: failure,
          ),
        );
      case Ok(:final value):
        if (value.isEmpty) {
          emit(const MistakesReviewState(status: MistakesReviewStatus.empty));
          return;
        }
        emit(
          MistakesReviewState(
            status: MistakesReviewStatus.active,
            exercises: value,
          ),
        );
    }
  }

  void updateInput(String value) {
    if (state.status != MistakesReviewStatus.active) return;
    emit(
      MistakesReviewState(
        status: state.status,
        exercises: state.exercises,
        currentIndex: state.currentIndex,
        input: value,
      ),
    );
  }

  Future<void> submit() async {
    final exercise = state.currentExercise;
    if (state.status != MistakesReviewStatus.active ||
        exercise == null ||
        state.input.trim().isEmpty) {
      return;
    }

    final expected = _expectedFor(exercise);
    final accepted = _acceptedFor(exercise);
    final result = _answerChecker.check(
      input: state.input,
      expected: expected,
      acceptedAnswers: accepted,
    );

    if (result.correct) {
      await _clearMistake(exercise.id);
    }
    if (isClosed) return;

    emit(
      MistakesReviewState(
        status: MistakesReviewStatus.feedback,
        exercises: state.exercises,
        currentIndex: state.currentIndex,
        input: state.input,
        lastResult: result,
      ),
    );
  }

  void next() {
    if (state.status != MistakesReviewStatus.feedback) return;
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.exercises.length) {
      emit(
        MistakesReviewState(
          status: MistakesReviewStatus.completed,
          exercises: state.exercises,
          currentIndex: nextIndex,
        ),
      );
      return;
    }
    emit(
      MistakesReviewState(
        status: MistakesReviewStatus.active,
        exercises: state.exercises,
        currentIndex: nextIndex,
      ),
    );
  }

  String _expectedFor(Exercise exercise) => switch (exercise) {
    McqImageExercise(:final answer) => answer,
    WordBankExercise(:final answer) => answer,
    TypeTranslateExercise(:final answer) => answer,
    ListenTapExercise(:final answer) => answer,
    ListenTypeExercise(:final answer) => answer,
    FillBlankExercise(:final answer) => answer,
    SpeakExercise(:final answer) => answer,
    MatchPairsExercise(:final pairs) => pairs.isEmpty ? '' : pairs.first.target,
  };

  List<String> _acceptedFor(Exercise exercise) => switch (exercise) {
    WordBankExercise(:final acceptedAnswers) => acceptedAnswers,
    TypeTranslateExercise(:final acceptedAnswers) => acceptedAnswers,
    ListenTypeExercise(:final acceptedAnswers) => acceptedAnswers,
    _ => const [],
  };
}

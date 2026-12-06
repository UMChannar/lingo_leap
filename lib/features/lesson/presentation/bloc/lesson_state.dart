import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/constants/app_constants.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/answer_result.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/services/lesson_queue.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_phase.dart';
import 'package:lingo_leap/features/progress/domain/entities/lesson_reward_result.dart';

const Object _unset = Object();

final class LessonState extends Equatable {
  const LessonState({
    this.lessonId = '',
    this.phase = LessonPhase.loading,
    this.content,
    this.queue = const LessonQueue(),
    this.hearts = AppConstants.startingHearts,
    this.combo = 0,
    this.maxCombo = 0,
    this.mistakes = 0,
    this.startedAt,
    this.answer = const NoAnswer(),
    this.lastResult,
    this.isFirstCompletedLesson = false,
    this.elapsed = Duration.zero,
    this.reward,
    this.isListening = false,
    this.speechUnavailable = false,
    this.failure,
  });

  final String lessonId;
  final LessonPhase phase;
  final LessonContent? content;
  final LessonQueue queue;
  final int hearts;
  final int combo;
  final int maxCombo;
  final int mistakes;
  final DateTime? startedAt;
  final LessonAnswer answer;
  final AnswerResult? lastResult;
  final bool isFirstCompletedLesson;
  final Duration elapsed;
  final LessonRewardResult? reward;
  final bool isListening;
  final bool speechUnavailable;
  final Failure? failure;

  Exercise? get currentExercise => queue.current;

  double get progress => queue.progress;

  bool get isInSession =>
      phase == LessonPhase.answering ||
      phase == LessonPhase.checking ||
      phase == LessonPhase.feedback;

  bool get showsCheckButton => currentExercise is! MatchPairsExercise;

  bool get canCheck {
    if (phase != LessonPhase.answering) return false;
    final exercise = currentExercise;
    if (exercise == null) return false;
    return switch (exercise) {
      McqImageExercise() || FillBlankExercise() =>
        answer is SingleChoiceAnswer &&
            (answer as SingleChoiceAnswer).selectedOption.isNotEmpty,
      WordBankExercise() || ListenTapExercise() =>
        answer is WordBankAnswer &&
            (answer as WordBankAnswer).selectedIndices.isNotEmpty,
      TypeTranslateExercise() || ListenTypeExercise() || SpeakExercise() =>
        answer is TextInputAnswer &&
            (answer as TextInputAnswer).text.trim().isNotEmpty,
      MatchPairsExercise() => false,
    };
  }

  int get accuracyPercent {
    final totalAttempts = queue.completedCount + mistakes;
    if (totalAttempts <= 0) return 100;
    return ((queue.completedCount * 100) / totalAttempts).round().clamp(0, 100);
  }

  LessonState copyWith({
    String? lessonId,
    LessonPhase? phase,
    Object? content = _unset,
    LessonQueue? queue,
    int? hearts,
    int? combo,
    int? maxCombo,
    int? mistakes,
    Object? startedAt = _unset,
    LessonAnswer? answer,
    Object? lastResult = _unset,
    bool? isFirstCompletedLesson,
    Duration? elapsed,
    Object? reward = _unset,
    bool? isListening,
    bool? speechUnavailable,
    Object? failure = _unset,
  }) {
    return LessonState(
      lessonId: lessonId ?? this.lessonId,
      phase: phase ?? this.phase,
      content: identical(content, _unset)
          ? this.content
          : content as LessonContent?,
      queue: queue ?? this.queue,
      hearts: hearts ?? this.hearts,
      combo: combo ?? this.combo,
      maxCombo: maxCombo ?? this.maxCombo,
      mistakes: mistakes ?? this.mistakes,
      startedAt: identical(startedAt, _unset)
          ? this.startedAt
          : startedAt as DateTime?,
      answer: answer ?? this.answer,
      lastResult: identical(lastResult, _unset)
          ? this.lastResult
          : lastResult as AnswerResult?,
      isFirstCompletedLesson:
          isFirstCompletedLesson ?? this.isFirstCompletedLesson,
      elapsed: elapsed ?? this.elapsed,
      reward: identical(reward, _unset)
          ? this.reward
          : reward as LessonRewardResult?,
      isListening: isListening ?? this.isListening,
      speechUnavailable: speechUnavailable ?? this.speechUnavailable,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    lessonId,
    phase,
    content,
    queue,
    hearts,
    combo,
    maxCombo,
    mistakes,
    startedAt,
    answer,
    lastResult,
    isFirstCompletedLesson,
    elapsed,
    reward,
    isListening,
    speechUnavailable,
    failure,
  ];
}

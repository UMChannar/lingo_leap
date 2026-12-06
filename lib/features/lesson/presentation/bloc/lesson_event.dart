import 'package:equatable/equatable.dart';

sealed class LessonEvent extends Equatable {
  const LessonEvent();

  @override
  List<Object?> get props => [];
}

final class LessonStarted extends LessonEvent {
  const LessonStarted(this.lessonId);

  final String lessonId;

  @override
  List<Object?> get props => [lessonId];
}

final class LessonRetried extends LessonEvent {
  const LessonRetried();
}

final class McqOptionSelected extends LessonEvent {
  const McqOptionSelected(this.optionText);

  final String optionText;

  @override
  List<Object?> get props => [optionText];
}

final class WordBankTileTapped extends LessonEvent {
  const WordBankTileTapped(this.tileIndex);

  final int tileIndex;

  @override
  List<Object?> get props => [tileIndex];
}

final class WordBankSelectedRemoved extends LessonEvent {
  const WordBankSelectedRemoved(this.answerPosition);

  final int answerPosition;

  @override
  List<Object?> get props => [answerPosition];
}

final class MatchTileTapped extends LessonEvent {
  const MatchTileTapped({required this.isTarget, required this.value});

  final bool isTarget;
  final String value;

  @override
  List<Object?> get props => [isTarget, value];
}

final class MatchMismatchCleared extends LessonEvent {
  const MatchMismatchCleared();
}

final class AnswerSubmitted extends LessonEvent {
  const AnswerSubmitted();
}

final class ContinuePressed extends LessonEvent {
  const ContinuePressed();
}

final class LessonRestarted extends LessonEvent {
  const LessonRestarted();
}

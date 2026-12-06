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

final class FillBlankOptionSelected extends LessonEvent {
  const FillBlankOptionSelected(this.optionText);

  final String optionText;

  @override
  List<Object?> get props => [optionText];
}

final class TextAnswerChanged extends LessonEvent {
  const TextAnswerChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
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

final class AudioRequested extends LessonEvent {
  const AudioRequested({this.slow = false});

  final bool slow;

  @override
  List<Object?> get props => [slow];
}

final class SpeakListenToggled extends LessonEvent {
  const SpeakListenToggled();
}

final class SpeakTranscriptUpdated extends LessonEvent {
  const SpeakTranscriptUpdated(this.transcript);

  final String transcript;

  @override
  List<Object?> get props => [transcript];
}

final class SpeakListeningStopped extends LessonEvent {
  const SpeakListeningStopped({this.hadError = false});

  final bool hadError;

  @override
  List<Object?> get props => [hadError];
}

final class SpeakSkipped extends LessonEvent {
  const SpeakSkipped();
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

import 'package:equatable/equatable.dart';

sealed class LessonAnswer extends Equatable {
  const LessonAnswer();
}

final class NoAnswer extends LessonAnswer {
  const NoAnswer();

  @override
  List<Object?> get props => [];
}

final class SingleChoiceAnswer extends LessonAnswer {
  const SingleChoiceAnswer(this.selectedOption);

  final String selectedOption;

  @override
  List<Object?> get props => [selectedOption];
}

final class TextInputAnswer extends LessonAnswer {
  const TextInputAnswer(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class WordBankAnswer extends LessonAnswer {
  const WordBankAnswer(this.selectedIndices);

  /// Indices into the exercise's `tiles` list in the order the learner tapped.
  final List<int> selectedIndices;

  @override
  List<Object?> get props => [selectedIndices];
}

final class MatchPairsAnswer extends LessonAnswer {
  const MatchPairsAnswer({
    this.matchedTargets = const {},
    this.selectedTarget,
    this.selectedNative,
    this.mismatchTarget,
    this.mismatchNative,
  });

  final Set<String> matchedTargets;
  final String? selectedTarget;
  final String? selectedNative;
  final String? mismatchTarget;
  final String? mismatchNative;

  bool get hasMismatch => mismatchTarget != null || mismatchNative != null;

  @override
  List<Object?> get props => [
    matchedTargets,
    selectedTarget,
    selectedNative,
    mismatchTarget,
    mismatchNative,
  ];
}

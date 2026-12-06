import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/fill_blank_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/listen_tap_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/listen_type_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/match_pairs_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/mcq_image_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/speak_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/type_translate_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/word_bank_exercise_view.dart';

class ExerciseWidgetRegistry extends StatelessWidget {
  const ExerciseWidgetRegistry({
    required this.exercise,
    required this.answer,
    required this.enabled,
    this.isListening = false,
    this.speechUnavailable = false,
    super.key,
  });

  final Exercise exercise;
  final LessonAnswer answer;
  final bool enabled;
  final bool isListening;
  final bool speechUnavailable;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LessonBloc>();
    return switch (exercise) {
      McqImageExercise() => McqImageExerciseView(
        exercise: exercise as McqImageExercise,
        selectedOption: answer is SingleChoiceAnswer
            ? (answer as SingleChoiceAnswer).selectedOption
            : null,
        enabled: enabled,
        onOptionSelected: (option) => bloc.add(McqOptionSelected(option)),
      ),
      WordBankExercise() => WordBankExerciseView(
        exercise: exercise as WordBankExercise,
        selectedIndices: answer is WordBankAnswer
            ? (answer as WordBankAnswer).selectedIndices
            : const [],
        enabled: enabled,
        onBankTileTapped: (index) => bloc.add(WordBankTileTapped(index)),
        onAnswerTileRemoved: (pos) => bloc.add(WordBankSelectedRemoved(pos)),
      ),
      TypeTranslateExercise() => TypeTranslateExerciseView(
        exercise: exercise as TypeTranslateExercise,
        text: answer is TextInputAnswer ? (answer as TextInputAnswer).text : '',
        enabled: enabled,
        onTextChanged: (text) => bloc.add(TextAnswerChanged(text)),
        onSubmitted: () => bloc.add(const AnswerSubmitted()),
      ),
      MatchPairsExercise() => MatchPairsExerciseView(
        exercise: exercise as MatchPairsExercise,
        answer: answer is MatchPairsAnswer
            ? answer as MatchPairsAnswer
            : const MatchPairsAnswer(),
        enabled: enabled,
        onTileTapped: ({required isTarget, required value}) =>
            bloc.add(MatchTileTapped(isTarget: isTarget, value: value)),
        onMismatchCleared: () => bloc.add(const MatchMismatchCleared()),
      ),
      ListenTapExercise() => ListenTapExerciseView(
        exercise: exercise as ListenTapExercise,
        selectedIndices: answer is WordBankAnswer
            ? (answer as WordBankAnswer).selectedIndices
            : const [],
        enabled: enabled,
        onPlayNormal: () => bloc.add(const AudioRequested()),
        onPlaySlow: () => bloc.add(const AudioRequested(slow: true)),
        onBankTileTapped: (index) => bloc.add(WordBankTileTapped(index)),
        onAnswerTileRemoved: (pos) => bloc.add(WordBankSelectedRemoved(pos)),
      ),
      ListenTypeExercise() => ListenTypeExerciseView(
        exercise: exercise as ListenTypeExercise,
        text: answer is TextInputAnswer ? (answer as TextInputAnswer).text : '',
        enabled: enabled,
        onPlayNormal: () => bloc.add(const AudioRequested()),
        onPlaySlow: () => bloc.add(const AudioRequested(slow: true)),
        onTextChanged: (text) => bloc.add(TextAnswerChanged(text)),
        onSubmitted: () => bloc.add(const AnswerSubmitted()),
      ),
      FillBlankExercise() => FillBlankExerciseView(
        exercise: exercise as FillBlankExercise,
        selectedOption: answer is SingleChoiceAnswer
            ? (answer as SingleChoiceAnswer).selectedOption
            : null,
        enabled: enabled,
        onOptionSelected: (option) => bloc.add(FillBlankOptionSelected(option)),
      ),
      SpeakExercise() => SpeakExerciseView(
        exercise: exercise as SpeakExercise,
        transcript: answer is TextInputAnswer
            ? (answer as TextInputAnswer).text
            : '',
        isListening: isListening,
        speechUnavailable: speechUnavailable,
        enabled: enabled,
        onPlayAudio: () => bloc.add(const AudioRequested()),
        onMicTapped: () => bloc.add(const SpeakListenToggled()),
        onSkip: () => bloc.add(const SpeakSkipped()),
      ),
    };
  }
}

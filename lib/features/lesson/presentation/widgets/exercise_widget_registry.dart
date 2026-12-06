import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/utils/extensions/context_l10n.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_answer.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_bloc.dart';
import 'package:lingo_leap/features/lesson/presentation/bloc/lesson_event.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/match_pairs_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/mcq_image_exercise_view.dart';
import 'package:lingo_leap/features/lesson/presentation/widgets/word_bank_exercise_view.dart';

class ExerciseWidgetRegistry extends StatelessWidget {
  const ExerciseWidgetRegistry({
    required this.exercise,
    required this.answer,
    required this.enabled,
    super.key,
  });

  final Exercise exercise;
  final LessonAnswer answer;
  final bool enabled;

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
      TypeTranslateExercise() ||
      ListenTapExercise() ||
      ListenTypeExercise() ||
      FillBlankExercise() ||
      SpeakExercise() => EmptyView(
        icon: Icons.construction_rounded,
        title: context.l10n.lessonUnsupportedExercise,
        message: '',
      ),
    };
  }
}

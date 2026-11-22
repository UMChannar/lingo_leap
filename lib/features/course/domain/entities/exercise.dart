import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/match_pair.dart';
import 'package:lingo_leap/features/course/domain/entities/mcq_option.dart';

sealed class Exercise extends Equatable {
  const Exercise({required this.id});

  final String id;
}

final class McqImageExercise extends Exercise {
  const McqImageExercise({
    required super.id,
    required this.prompt,
    required this.options,
    required this.answer,
  });

  final String prompt;
  final List<McqOption> options;
  final String answer;

  @override
  List<Object?> get props => [id, prompt, options, answer];
}

final class WordBankExercise extends Exercise {
  const WordBankExercise({
    required super.id,
    required this.prompt,
    required this.answer,
    required this.acceptedAnswers,
    required this.tiles,
  });

  final String prompt;
  final String answer;
  final List<String> acceptedAnswers;
  final List<String> tiles;

  @override
  List<Object?> get props => [id, prompt, answer, acceptedAnswers, tiles];
}

final class TypeTranslateExercise extends Exercise {
  const TypeTranslateExercise({
    required super.id,
    required this.prompt,
    required this.answer,
    required this.acceptedAnswers,
  });

  final String prompt;
  final String answer;
  final List<String> acceptedAnswers;

  @override
  List<Object?> get props => [id, prompt, answer, acceptedAnswers];
}

final class MatchPairsExercise extends Exercise {
  const MatchPairsExercise({required super.id, required this.pairs});

  final List<MatchPair> pairs;

  @override
  List<Object?> get props => [id, pairs];
}

final class ListenTapExercise extends Exercise {
  const ListenTapExercise({
    required super.id,
    required this.answer,
    required this.tiles,
  });

  final String answer;
  final List<String> tiles;

  @override
  List<Object?> get props => [id, answer, tiles];
}

final class ListenTypeExercise extends Exercise {
  const ListenTypeExercise({
    required super.id,
    required this.answer,
    required this.acceptedAnswers,
  });

  final String answer;
  final List<String> acceptedAnswers;

  @override
  List<Object?> get props => [id, answer, acceptedAnswers];
}

final class FillBlankExercise extends Exercise {
  const FillBlankExercise({
    required super.id,
    required this.prompt,
    required this.translation,
    required this.options,
    required this.answer,
  });

  final String prompt;
  final String translation;
  final List<String> options;
  final String answer;

  @override
  List<Object?> get props => [id, prompt, translation, options, answer];
}

final class SpeakExercise extends Exercise {
  const SpeakExercise({
    required super.id,
    required this.answer,
    required this.translation,
  });

  final String answer;
  final String translation;

  @override
  List<Object?> get props => [id, answer, translation];
}

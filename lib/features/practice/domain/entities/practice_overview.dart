import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';

class PracticeOverview extends Equatable {
  const PracticeOverview({
    required this.dueWordsCount,
    required this.totalWordsCount,
    required this.mistakesCount,
    this.weakWords = const [],
  });

  final int dueWordsCount;
  final int totalWordsCount;
  final int mistakesCount;
  final List<LearnedWord> weakWords;

  bool get hasAnythingToPractice => totalWordsCount > 0 || mistakesCount > 0;

  @override
  List<Object?> get props => [
    dueWordsCount,
    totalWordsCount,
    mistakesCount,
    weakWords,
  ];
}

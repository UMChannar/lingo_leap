import 'package:equatable/equatable.dart';

class AnswerResult extends Equatable {
  const AnswerResult({
    required this.correct,
    required this.typo,
    required this.expected,
  });

  final bool correct;
  final bool typo;
  final String expected;

  @override
  List<Object?> get props => [correct, typo, expected];
}

import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/tip_example.dart';

class GrammarTip extends Equatable {
  const GrammarTip({
    required this.title,
    required this.body,
    required this.examples,
  });

  final String title;

  /// May contain `**bold**` markers.
  final String body;
  final List<TipExample> examples;

  @override
  List<Object?> get props => [title, body, examples];
}

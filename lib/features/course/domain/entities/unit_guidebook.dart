import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/grammar_tip.dart';
import 'package:lingo_leap/features/course/domain/entities/key_phrase.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';

class UnitGuidebook extends Equatable {
  const UnitGuidebook({
    required this.unitId,
    required this.unitNumber,
    required this.unitTitle,
    required this.unitDescription,
    required this.color,
    required this.keyPhrases,
    required this.tips,
  });

  final String unitId;
  final int unitNumber;
  final String unitTitle;
  final String unitDescription;
  final UnitColor color;
  final List<KeyPhrase> keyPhrases;
  final List<GrammarTip> tips;

  @override
  List<Object?> get props => [
    unitId,
    unitNumber,
    unitTitle,
    unitDescription,
    color,
    keyPhrases,
    tips,
  ];
}

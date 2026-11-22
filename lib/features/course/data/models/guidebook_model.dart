import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';
import 'package:lingo_leap/features/course/domain/entities/grammar_tip.dart';
import 'package:lingo_leap/features/course/domain/entities/key_phrase.dart';
import 'package:lingo_leap/features/course/domain/entities/tip_example.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';

class GuidebookModel extends Equatable {
  const GuidebookModel({required this.keyPhrases, required this.tips});

  factory GuidebookModel.fromJson(Map<String, Object?> json) {
    return GuidebookModel(
      keyPhrases: [
        for (final p in JsonFields.objects(json, 'keyPhrases'))
          KeyPhrase(
            target: JsonFields.string(p, 'target'),
            native: JsonFields.string(p, 'native'),
          ),
      ],
      tips: [
        for (final t in JsonFields.objects(json, 'tips'))
          GrammarTip(
            title: JsonFields.string(t, 'title'),
            body: JsonFields.string(t, 'body'),
            examples: [
              for (final e in JsonFields.objects(t, 'examples'))
                TipExample(
                  target: JsonFields.string(e, 'target'),
                  label: JsonFields.string(e, 'label'),
                ),
            ],
          ),
      ],
    );
  }

  final List<KeyPhrase> keyPhrases;
  final List<GrammarTip> tips;

  Map<String, Object?> toJson() => {
    'keyPhrases': [
      for (final p in keyPhrases) {'target': p.target, 'native': p.native},
    ],
    'tips': [
      for (final t in tips)
        {
          'title': t.title,
          'body': t.body,
          'examples': [
            for (final e in t.examples) {'target': e.target, 'label': e.label},
          ],
        },
    ],
  };

  UnitGuidebook toEntity({
    required String unitId,
    required int unitNumber,
    required String unitTitle,
    required String unitDescription,
    required UnitColor color,
  }) {
    return UnitGuidebook(
      unitId: unitId,
      unitNumber: unitNumber,
      unitTitle: unitTitle,
      unitDescription: unitDescription,
      color: color,
      keyPhrases: keyPhrases,
      tips: tips,
    );
  }

  @override
  List<Object?> get props => [keyPhrases, tips];
}

import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/features/course/data/models/json_fields.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/course/domain/entities/match_pair.dart';
import 'package:lingo_leap/features/course/domain/entities/mcq_option.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';

class ExerciseModel extends Equatable {
  const ExerciseModel({
    required this.id,
    required this.lessonId,
    required this.position,
    required this.type,
    required this.payload,
  });

  /// Parses one exercise from course JSON and validates it by building the
  /// entity once.
  factory ExerciseModel.fromJson(
    Map<String, Object?> json, {
    required String lessonId,
    required int position,
  }) {
    final model = ExerciseModel(
      id: JsonFields.string(json, 'id'),
      lessonId: lessonId,
      position: position,
      type: JsonFields.string(json, 'type'),
      payload: {
        for (final entry in json.entries)
          if (entry.key != 'id' && entry.key != 'type') entry.key: entry.value,
      },
    );
    model.toEntity();
    return model;
  }

  factory ExerciseModel.fromMap(Map<String, Object?> map) {
    try {
      final decoded = jsonDecode(map['data']! as String);
      return ExerciseModel(
        id: map['id']! as String,
        lessonId: map['lesson_id']! as String,
        position: map['position']! as int,
        type: map['type']! as String,
        payload: (decoded as Map<String, Object?>),
      );
    } on Object {
      throw const CacheException('Malformed exercise row');
    }
  }

  final String id;
  final String lessonId;
  final int position;
  final String type;
  final Map<String, Object?> payload;

  Map<String, Object?> toMap() => {
    'id': id,
    'lesson_id': lessonId,
    'position': position,
    'type': type,
    'data': jsonEncode(payload),
  };

  Exercise toEntity() {
    final p = payload;
    switch (type) {
      case 'mcq_image':
        return McqImageExercise(
          id: id,
          prompt: JsonFields.string(p, 'prompt'),
          options: [
            for (final o in JsonFields.objects(p, 'options'))
              McqOption(
                text: JsonFields.string(o, 'text'),
                picture: JsonFields.enumValue(PictureKey.values, o, 'imageKey'),
              ),
          ],
          answer: JsonFields.string(p, 'answer'),
        );
      case 'word_bank':
        return WordBankExercise(
          id: id,
          prompt: JsonFields.string(p, 'prompt'),
          answer: JsonFields.string(p, 'answer'),
          acceptedAnswers: JsonFields.strings(
            p,
            'acceptedAnswers',
            optional: true,
          ),
          tiles: JsonFields.strings(p, 'tiles'),
        );
      case 'type_translate':
        return TypeTranslateExercise(
          id: id,
          prompt: JsonFields.string(p, 'prompt'),
          answer: JsonFields.string(p, 'answer'),
          acceptedAnswers: JsonFields.strings(
            p,
            'acceptedAnswers',
            optional: true,
          ),
        );
      case 'match_pairs':
        return MatchPairsExercise(
          id: id,
          pairs: [
            for (final pair in JsonFields.objects(p, 'pairs'))
              MatchPair(
                target: JsonFields.string(pair, 'target'),
                native: JsonFields.string(pair, 'native'),
              ),
          ],
        );
      case 'listen_tap':
        return ListenTapExercise(
          id: id,
          answer: JsonFields.string(p, 'answer'),
          tiles: JsonFields.strings(p, 'tiles'),
        );
      case 'listen_type':
        return ListenTypeExercise(
          id: id,
          answer: JsonFields.string(p, 'answer'),
          acceptedAnswers: JsonFields.strings(
            p,
            'acceptedAnswers',
            optional: true,
          ),
        );
      case 'fill_blank':
        return FillBlankExercise(
          id: id,
          prompt: JsonFields.string(p, 'prompt'),
          translation: JsonFields.string(p, 'translation'),
          options: JsonFields.strings(p, 'options'),
          answer: JsonFields.string(p, 'answer'),
        );
      case 'speak':
        return SpeakExercise(
          id: id,
          answer: JsonFields.string(p, 'answer'),
          translation: JsonFields.string(p, 'translation'),
        );
      default:
        final message = 'Unknown exercise type: $type';
        AppLogger.error(message);
        throw CacheException(message);
    }
  }

  @override
  List<Object?> get props => [id, lessonId, position, type, payload];
}

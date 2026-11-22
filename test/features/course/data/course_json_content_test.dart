import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';

String _normalise(String text) => text
    .split(RegExp(r'\s+'))
    .map((w) => w.replaceAll(RegExp('[¿¡?!.,;:"]'), '').toLowerCase())
    .where((w) => w.isNotEmpty)
    .join(' ');

List<String> _words(String text) =>
    _normalise(text).split(' ').where((w) => w.isNotEmpty).toList();

void main() {
  final raw = jsonDecode(
    File('assets/content/es_en/course.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final units = (raw['units']! as List).cast<Map<String, Object?>>();

  Iterable<Map<String, Object?>> lessons(Map<String, Object?> unit) =>
      (unit['lessons']! as List).cast<Map<String, Object?>>();

  Iterable<Map<String, Object?>> exercises(Map<String, Object?> lesson) =>
      (lesson['exercises']! as List).cast<Map<String, Object?>>();

  final allExercises = [
    for (final u in units)
      for (final l in lessons(u))
        for (final e in exercises(l)) e,
  ];

  test('parses with the production models', () {
    final model = CourseContentModel.fromJson(raw, expectedCourseId: 'es_en');
    expect(model.units, hasLength(3));
    expect(model.from, 'en');
    expect(model.to, 'es');
  });

  test('has 3 units, each with 5 lessons then a checkpoint', () {
    expect(raw['id'], 'es_en');
    expect(raw['contentVersion'], isA<int>());
    expect(units, hasLength(3));
    for (final u in units) {
      final ls = lessons(u).toList();
      expect(ls, hasLength(6));
      expect(ls.take(5).map((l) => l['kind']), everyElement('lesson'));
      expect(ls.last['kind'], 'checkpoint');
      expect(ls.last['id'], '${u['id']}.cp');
    }
    expect(units.map((u) => u['title']), [
      'Greetings & basics',
      'Food & drink',
      'Travel & places',
    ]);
  });

  test('every lesson has 10 exercises, 180 in total', () {
    for (final u in units) {
      for (final l in lessons(u)) {
        expect(exercises(l), hasLength(10), reason: '${l['id']}');
      }
    }
    expect(allExercises, hasLength(180));
  });

  test('every unit uses all 8 exercise types', () {
    const all = {
      'mcq_image',
      'word_bank',
      'type_translate',
      'match_pairs',
      'listen_tap',
      'listen_type',
      'fill_blank',
      'speak',
    };
    for (final u in units) {
      final types = {
        for (final l in lessons(u))
          for (final e in exercises(l)) e['type']! as String,
      };
      expect(types, all, reason: '${u['id']}');
    }
  });

  test('ids are unique and prefixed by their parent', () {
    final ids = <String>{};
    for (final u in units) {
      final uid = u['id']! as String;
      expect(uid, startsWith('es_en.'));
      expect(ids.add(uid), isTrue);
      for (final l in lessons(u)) {
        final lid = l['id']! as String;
        expect(lid, startsWith('$uid.'));
        expect(ids.add(lid), isTrue);
        for (final e in exercises(l)) {
          final eid = e['id']! as String;
          expect(eid, startsWith('$lid.'));
          expect(ids.add(eid), isTrue, reason: eid);
        }
      }
    }
  });

  test('match_pairs have exactly 5 pairs', () {
    for (final e in allExercises.where((e) => e['type'] == 'match_pairs')) {
      expect(e['pairs'], hasLength(5), reason: '${e['id']}');
    }
  });

  test('fill_blank has one blank, 3 options and the answer among them', () {
    for (final e in allExercises.where((e) => e['type'] == 'fill_blank')) {
      final prompt = e['prompt']! as String;
      expect('___'.allMatches(prompt), hasLength(1), reason: '${e['id']}');
      final options = (e['options']! as List).cast<String>();
      expect(options, hasLength(3), reason: '${e['id']}');
      expect(options.toSet(), hasLength(3));
      expect(options, contains(e['answer']), reason: '${e['id']}');
    }
  });

  test('mcq_image has 3-4 options, a matching answer and valid image keys', () {
    final keys = PictureKey.values.map((k) => k.name).toSet();
    for (final e in allExercises.where((e) => e['type'] == 'mcq_image')) {
      final options = (e['options']! as List).cast<Map<String, Object?>>();
      expect(options.length, inInclusiveRange(3, 4), reason: '${e['id']}');
      expect(options.map((o) => o['text']), contains(e['answer']));
      final optionKeys = options.map((o) => o['imageKey']).toList();
      expect(keys.containsAll(optionKeys.cast<String>()), isTrue);
      expect(optionKeys.toSet(), hasLength(optionKeys.length));
    }
  });

  test('word_bank and listen_tap tiles cover the answer plus 2-4 extras', () {
    final tiled = allExercises.where(
      (e) => e['type'] == 'word_bank' || e['type'] == 'listen_tap',
    );
    for (final e in tiled) {
      final answer = _words(e['answer']! as String);
      final tiles = (e['tiles']! as List)
          .cast<String>()
          .map(_normalise)
          .toList();
      final remaining = [...tiles];
      for (final word in answer) {
        expect(
          remaining.remove(word),
          isTrue,
          reason: '${e['id']} lacks $word',
        );
      }
      expect(remaining.length, inInclusiveRange(2, 4), reason: '${e['id']}');
      expect(
        remaining.every((extra) => !answer.contains(extra)),
        isTrue,
        reason: '${e['id']} distractor is part of the answer',
      );
    }
  });

  test(
    'answers use ASCII apostrophes and no curly quotes outside guidebooks',
    () {
      for (final u in units) {
        for (final l in lessons(u)) {
          expect(jsonEncode(l), isNot(contains('’')), reason: '${l['id']}');
        }
      }
    },
  );

  test(
    'guidebooks have 3-5 phrases and 1-2 tips of 2 examples, balanced bold',
    () {
      for (final u in units) {
        final book = u['guidebook']! as Map<String, Object?>;
        final phrases = book['keyPhrases']! as List;
        final tips = (book['tips']! as List).cast<Map<String, Object?>>();
        expect(phrases.length, inInclusiveRange(3, 5));
        expect(tips.length, inInclusiveRange(1, 2));
        for (final tip in tips) {
          expect(tip['examples'], hasLength(2));
          expect('**'.allMatches(tip['body']! as String).length.isEven, isTrue);
        }
      }
    },
  );

  test('unit 1 guidebook starts with the mockup text verbatim', () {
    final book = units.first['guidebook']! as Map<String, Object?>;
    final phrases = (book['keyPhrases']! as List).cast<Map<String, Object?>>();
    expect(phrases.take(3).map((p) => [p['target'], p['native']]), [
      ['Hola, ¿qué tal?', 'Hi, how’s it going?'],
      ['Me llamo Ana.', 'My name is Ana.'],
      ['Mucho gusto.', 'Nice to meet you.'],
    ]);
    final tip = (book['tips']! as List).first as Map<String, Object?>;
    expect(tip['title'], 'Two ways to say “you”');
    expect(
      tip['body'],
      'Use **tú** with friends and family. '
      'Use **usted** with strangers, elders and at work.',
    );
    final examples = (tip['examples']! as List).cast<Map<String, Object?>>();
    expect(examples.map((e) => [e['target'], e['label']]), [
      ['¿Cómo estás?', 'informal'],
      ['¿Cómo está?', 'formal'],
    ]);
  });

  test('type_translate answers carry accepted variants where useful', () {
    final ana = allExercises.firstWhere((e) => e['prompt'] == 'I am Ana.');
    expect(ana['answer'], 'Soy Ana.');
    expect(ana['acceptedAnswers'], contains('Yo soy Ana.'));
  });
}

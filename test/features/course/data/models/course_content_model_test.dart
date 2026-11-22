import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';

Map<String, Object?> validCourse() => {
  'id': 'es_en',
  'from': 'en',
  'to': 'es',
  'contentVersion': 2,
  'units': [
    {
      'id': 'es_en.u1',
      'title': 'Greetings',
      'description': 'Say hello.',
      'color': 'leap',
      'guidebook': {
        'keyPhrases': [
          {'target': 'Hola', 'native': 'Hello'},
        ],
        'tips': [
          {
            'title': 'T',
            'body': 'B **x**',
            'examples': [
              {'target': 'a', 'label': 'b'},
            ],
          },
        ],
      },
      'lessons': [
        {
          'id': 'es_en.u1.l1',
          'kind': 'lesson',
          'title': 'Hello!',
          'exercises': [
            {
              'id': 'es_en.u1.l1.e01',
              'type': 'speak',
              'answer': 'Hola.',
              'translation': 'Hello.',
            },
          ],
        },
        {
          'id': 'es_en.u1.cp',
          'kind': 'checkpoint',
          'title': 'Unit checkpoint',
          'exercises': [
            {
              'id': 'es_en.u1.cp.e01',
              'type': 'speak',
              'answer': 'Hola.',
              'translation': 'Hello.',
            },
          ],
        },
      ],
    },
  ],
};

CourseContentModel parse(Map<String, Object?> json) =>
    CourseContentModel.fromJson(json, expectedCourseId: 'es_en');

void main() {
  test('parses a valid course and derives positions from array order', () {
    final model = parse(validCourse());
    expect(model.contentVersion, 2);
    expect(model.from, 'en');
    expect(model.to, 'es');
    final unit = model.units.single;
    expect(unit.position, 0);
    expect(unit.color, UnitColor.leap);
    expect(unit.lessons.map((l) => l.position), [0, 1]);
    expect(unit.lessons.last.kind, LessonKind.checkpoint);
    expect(unit.lessons.first.exercises.single.position, 0);
    expect(unit.toGuidebookEntity().unitNumber, 1);
  });

  final failures = <String, void Function(Map<String, Object?>)>{
    'unknown unit color': (j) =>
        ((j['units']! as List).first as Map)['color'] = 'pink',
    'unknown lesson kind': (j) =>
        (((j['units']! as List).first as Map)['lessons'] as List)
                .cast<Map>()
                .first['kind'] =
            'boss',
    'course id mismatch': (j) => j['id'] = 'fr_en',
    'empty units': (j) => j['units'] = <Object?>[],
    'version below 1': (j) => j['contentVersion'] = 0,
    'version not an int': (j) => j['contentVersion'] = '1',
    'missing guidebook': (j) =>
        ((j['units']! as List).first as Map).remove('guidebook'),
    'lesson without exercises': (j) =>
        (((j['units']! as List).first as Map)['lessons'] as List)
                .cast<Map>()
                .first['exercises'] =
            <Object?>[],
  };

  failures.forEach((name, mutate) {
    test('$name throws CacheException', () {
      final json = validCourse();
      mutate(json);
      expect(() => parse(json), throwsA(isA<CacheException>()));
    });
  });
}

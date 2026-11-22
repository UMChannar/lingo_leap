import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_progress.dart';
import 'package:lingo_leap/features/course/domain/entities/node_state.dart';
import 'package:lingo_leap/features/course/domain/services/path_state_calculator.dart';

import '../../course_fixtures.dart';

void main() {
  const calculator = PathStateCalculator();

  List<NodeState> states(LearningPath path) => [
    for (final unit in path.units)
      for (final node in unit.nodes) node.state,
  ];

  LearningPath build(Map<String, LessonProgress> progress) =>
      calculator.build(buildOutline(progress: progress));

  const c = NodeState.completed;
  const cur = NodeState.current;
  const l = NodeState.locked;

  final cases =
      <
        ({
          String name,
          Map<String, LessonProgress> progress,
          List<NodeState> expected,
          String? current,
        })
      >[
        (
          name: 'no progress: first lesson is current',
          progress: {},
          expected: [cur, l, l, l, l, l],
          current: 'es_en.u1.l1',
        ),
        (
          name: 'partial progress',
          progress: {'es_en.u1.l1': done('es_en.u1.l1')},
          expected: [c, cur, l, l, l, l],
          current: 'es_en.u1.l2',
        ),
        (
          name: 'all lessons done: checkpoint is current',
          progress: {
            'es_en.u1.l1': done('es_en.u1.l1'),
            'es_en.u1.l2': done('es_en.u1.l2'),
          },
          expected: [c, c, cur, l, l, l],
          current: 'es_en.u1.cp',
        ),
        (
          name: 'checkpoint done: next unit lesson 1 is current',
          progress: {
            'es_en.u1.l1': done('es_en.u1.l1'),
            'es_en.u1.l2': done('es_en.u1.l2'),
            'es_en.u1.cp': done('es_en.u1.cp'),
          },
          expected: [c, c, c, cur, l, l],
          current: 'es_en.u2.l1',
        ),
        (
          name: 'everything done: no current node',
          progress: {
            for (final id in [
              'es_en.u1.l1',
              'es_en.u1.l2',
              'es_en.u1.cp',
              'es_en.u2.l1',
              'es_en.u2.l2',
              'es_en.u2.cp',
            ])
              id: done(id),
          },
          expected: [c, c, c, c, c, c],
          current: null,
        ),
        (
          name: 'a completed lesson after the current one stays completed',
          progress: {'es_en.u1.l2': done('es_en.u1.l2')},
          expected: [cur, c, l, l, l, l],
          current: 'es_en.u1.l1',
        ),
        (
          name: 'orphan progress rows are ignored',
          progress: {'es_en.gone': done('es_en.gone')},
          expected: [cur, l, l, l, l, l],
          current: 'es_en.u1.l1',
        ),
      ];

  for (final t in cases) {
    test(t.name, () {
      final path = build(t.progress);
      expect(states(path), t.expected);
      expect(path.currentLessonId, t.current);
      expect(
        states(path).where((s) => s == cur).length,
        t.current == null ? 0 : 1,
      );
    });
  }

  test('a started current lesson is flagged isStarted', () {
    final path = build({'es_en.u1.l1': started('es_en.u1.l1')});
    expect(path.units.first.nodes.first.isStarted, isTrue);
    expect(path.units.first.nodes[1].isStarted, isFalse);
  });

  test('an unstarted current lesson is not flagged isStarted', () {
    expect(build({}).units.first.nodes.first.isStarted, isFalse);
  });

  test('an empty outline has no current lesson and isEmpty', () {
    final path = calculator.build(
      const CourseOutline(courseId: 'es_en', units: [], progress: {}),
    );
    expect(path.isEmpty, isTrue);
    expect(path.currentLessonId, isNull);
  });

  test('keeps units and lessons in order', () {
    final path = build({});
    expect(path.units.map((u) => u.unit.id), ['es_en.u1', 'es_en.u2']);
    expect(path.units.first.nodes.map((n) => n.lesson.id), [
      'es_en.u1.l1',
      'es_en.u1.l2',
      'es_en.u1.cp',
    ]);
    expect(path.isEmpty, isFalse);
  });
}

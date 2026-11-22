import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/course_unit.dart';
import 'package:lingo_leap/features/course/domain/entities/key_phrase.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_progress.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_color.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';

/// Builds `unitCount` units with `lessonsPerUnit` lessons then a checkpoint.
CourseOutline buildOutline({
  int unitCount = 2,
  int lessonsPerUnit = 2,
  Map<String, LessonProgress> progress = const {},
}) {
  const colors = UnitColor.values;
  return CourseOutline(
    courseId: 'es_en',
    progress: progress,
    units: [
      for (var u = 0; u < unitCount; u++)
        CourseUnit(
          id: 'es_en.u${u + 1}',
          position: u,
          title: 'Unit title ${u + 1}',
          description: 'Unit description ${u + 1}',
          color: colors[u % colors.length],
          lessons: [
            for (var l = 0; l < lessonsPerUnit; l++)
              CourseLesson(
                id: 'es_en.u${u + 1}.l${l + 1}',
                unitId: 'es_en.u${u + 1}',
                position: l,
                kind: LessonKind.lesson,
                title: 'Lesson ${l + 1}',
              ),
            CourseLesson(
              id: 'es_en.u${u + 1}.cp',
              unitId: 'es_en.u${u + 1}',
              position: lessonsPerUnit,
              kind: LessonKind.checkpoint,
              title: 'Unit checkpoint',
            ),
          ],
        ),
    ],
  );
}

LessonProgress done(String lessonId) => LessonProgress(
  lessonId: lessonId,
  startedAt: DateTime.utc(2026),
  completedAt: DateTime.utc(2026, 1, 2),
  timesCompleted: 1,
);

LessonProgress started(String lessonId) => LessonProgress(
  lessonId: lessonId,
  startedAt: DateTime.utc(2026),
  completedAt: null,
  timesCompleted: 0,
);

const sampleGuidebook = UnitGuidebook(
  unitId: 'es_en.u1',
  unitNumber: 1,
  unitTitle: 'Greetings & basics',
  unitDescription: 'Say hello.',
  color: UnitColor.leap,
  keyPhrases: [KeyPhrase(target: 'Hola', native: 'Hello')],
  tips: [],
);

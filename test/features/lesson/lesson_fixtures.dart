import 'package:lingo_leap/features/course/domain/entities/course_lesson.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/course/domain/entities/lesson_kind.dart';
import 'package:lingo_leap/features/course/domain/entities/match_pair.dart';
import 'package:lingo_leap/features/course/domain/entities/mcq_option.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';

const mcqExercise = McqImageExercise(
  id: 'es_en.u1.l1.e01',
  prompt: 'Which one is “the woman”?',
  options: [
    McqOption(text: 'la mujer', picture: PictureKey.woman),
    McqOption(text: 'la niña', picture: PictureKey.girl),
    McqOption(text: 'el hombre', picture: PictureKey.man),
  ],
  answer: 'la mujer',
);

const wordBankExercise = WordBankExercise(
  id: 'es_en.u1.l1.e03',
  prompt: 'Good morning, Ana.',
  answer: 'Buenos días, Ana.',
  acceptedAnswers: ['Buen día, Ana.', 'Ana, buenos días.'],
  tiles: ['hola', 'buenos', 'Ana', 'noches', 'días'],
);

const matchPairsExercise = MatchPairsExercise(
  id: 'es_en.u1.l1.e02',
  pairs: [
    MatchPair(target: 'Hola', native: 'Hello'),
    MatchPair(target: 'Adiós', native: 'Goodbye'),
    MatchPair(target: 'Gracias', native: 'Thank you'),
  ],
);

const typeTranslateExercise = TypeTranslateExercise(
  id: 'es_en.u1.l1.e06',
  prompt: 'Hi, how are you?',
  answer: 'Hola, ¿qué tal?',
  acceptedAnswers: ['Hola, ¿cómo estás?'],
);

const fillBlankExercise = FillBlankExercise(
  id: 'es_en.u1.l1.e04',
  prompt: '¡___ días!',
  translation: 'Good morning!',
  options: ['Bueno', 'Buenas', 'Buenos'],
  answer: 'Buenos',
);

const listenTapExercise = ListenTapExercise(
  id: 'es_en.u1.l1.e05',
  answer: 'Buenas tardes, ¿qué tal?',
  tiles: ['buenas', 'tardes', 'qué', 'noches', 'tal'],
);

const listenTypeExercise = ListenTypeExercise(
  id: 'es_en.u1.l1.e08',
  answer: 'Muchas gracias.',
  acceptedAnswers: ['Muchas gracias'],
);

const speakExercise = SpeakExercise(
  id: 'es_en.u1.l1.e09',
  answer: 'Buenos días.',
  translation: 'Good morning.',
);

const sampleLesson = CourseLesson(
  id: 'es_en.u1.l1',
  unitId: 'es_en.u1',
  position: 0,
  kind: LessonKind.lesson,
  title: 'Hello!',
);

const sampleCheckpoint = CourseLesson(
  id: 'es_en.u1.cp',
  unitId: 'es_en.u1',
  position: 5,
  kind: LessonKind.checkpoint,
  title: 'Unit 1 checkpoint',
);

LessonContent sampleLessonContent({
  CourseLesson lesson = sampleLesson,
  List<Exercise>? exercises,
}) {
  return LessonContent(
    courseId: 'es_en',
    unitTitle: 'Greetings & basics',
    lesson: lesson,
    exercises: exercises ?? [mcqExercise, wordBankExercise, matchPairsExercise],
  );
}

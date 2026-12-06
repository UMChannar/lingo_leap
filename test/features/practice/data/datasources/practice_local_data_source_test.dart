import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/practice/data/datasources/practice_local_data_source.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/services/sm2_scheduler.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  sqfliteFfiInit();

  late Database db;
  late DbChangeNotifier notifier;
  late PracticeLocalDataSource dataSource;
  final now = DateTime.utc(2026, 3, 10, 12);

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    notifier = DbChangeNotifier();
    dataSource = PracticeLocalDataSource(
      db,
      notifier,
      _FixedClock(now),
      const Sm2Scheduler(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test(
    'records learned words, prioritizes due words and updates via SM-2',
    () async {
      await dataSource.recordLearnedWords(
        const RecordLearnedWordsParams(
          courseId: 'es_en',
          words: [
            PracticeWordInput(target: 'Hola', native: 'Hello'),
            PracticeWordInput(target: 'Adiós', native: 'Goodbye'),
          ],
        ),
      );

      final overview = await dataSource.getOverview();
      expect(overview.totalWordsCount, 2);
      expect(overview.dueWordsCount, 2);

      final vocab = await dataSource.getVocabulary();
      expect(vocab, hasLength(2));

      final reviewed = await dataSource.reviewWord(
        ReviewWordParams(wordId: vocab.first.id, quality: 5),
      );
      expect(reviewed.strength, 0.5);
      expect(reviewed.intervalDays, 1);
      expect(reviewed.dueAt, now.add(const Duration(days: 1)));

      final updatedOverview = await dataSource.getOverview();
      expect(updatedOverview.dueWordsCount, 1);
    },
  );

  test('records, loads and clears mistake exercises', () async {
    await db.insert(DbTables.units, {
      'id': 'u1',
      'course_id': 'es_en',
      'position': 0,
      'title': 'U1',
      'description': 'D',
      'color': 'leap',
      'guidebook': '{}',
    });
    await db.insert(DbTables.lessons, {
      'id': 'l1',
      'unit_id': 'u1',
      'position': 0,
      'kind': 'lesson',
      'title': 'L1',
    });
    await db.insert(DbTables.exercises, {
      'id': 'e1',
      'lesson_id': 'l1',
      'position': 0,
      'type': 'type_translate',
      'data': '{"prompt":"Hello","answer":"Hola","acceptedAnswers":["¡Hola!"]}',
    });

    await dataSource.recordMistake(
      const RecordMistakeParams(
        exerciseId: 'e1',
        lessonId: 'l1',
        courseId: 'es_en',
      ),
    );

    final mistakes = await dataSource.getMistakeExercises();
    expect(mistakes, hasLength(1));
    expect(mistakes.first.id, 'e1');

    await dataSource.clearMistake('e1');
    expect(await dataSource.getMistakeExercises(), isEmpty);
  });
}

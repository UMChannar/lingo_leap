import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/data/models/exercise_model.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/practice/data/models/learned_word_model.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/services/sm2_scheduler.dart';
import 'package:sqflite/sqflite.dart';

class PracticeLocalDataSource {
  const PracticeLocalDataSource(
    this._db,
    this._notifier,
    this._clock,
    this._scheduler,
  );

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final Sm2Scheduler _scheduler;

  static const Set<String> _watchedTables = {DbTables.words, DbTables.mistakes};

  Stream<PracticeOverview> watchOverview() async* {
    yield await getOverview();
    await for (final changed in _notifier.changes) {
      if (changed.any(_watchedTables.contains)) {
        yield await getOverview();
      }
    }
  }

  Stream<List<LearnedWord>> watchVocabulary() async* {
    yield await getVocabulary();
    await for (final changed in _notifier.changes) {
      if (changed.contains(DbTables.words)) {
        yield await getVocabulary();
      }
    }
  }

  Future<PracticeOverview> getOverview() async {
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      final totalRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.words}',
      );
      final dueRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.words} WHERE due_at <= ?',
        [nowMs],
      );
      final mistakeRows = await _db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${DbTables.mistakes}',
      );
      final weakRows = await _db.query(
        DbTables.words,
        orderBy: 'strength ASC, due_at ASC',
        limit: 5,
      );

      return PracticeOverview(
        dueWordsCount: (dueRows.first['count'] as int?) ?? 0,
        totalWordsCount: (totalRows.first['count'] as int?) ?? 0,
        mistakesCount: (mistakeRows.first['count'] as int?) ?? 0,
        weakWords: weakRows
            .map((r) => LearnedWordModel.fromMap(r).toEntity())
            .toList(),
      );
    } on Object {
      throw const CacheException('Could not load practice overview');
    }
  }

  Future<List<LearnedWord>> getVocabulary() async {
    try {
      final rows = await _db.query(
        DbTables.words,
        orderBy: 'strength ASC, target COLLATE NOCASE ASC',
      );
      return rows.map((r) => LearnedWordModel.fromMap(r).toEntity()).toList();
    } on Object {
      throw const CacheException('Could not load vocabulary');
    }
  }

  Future<List<LearnedWord>> getPracticeWords({int limit = 10}) async {
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      // Prioritize due words first, then weakest words so the learner can
      // always run a practice session once they have learned words.
      final rows = await _db.rawQuery(
        '''
        SELECT * FROM ${DbTables.words}
        ORDER BY CASE WHEN due_at <= ? THEN 0 ELSE 1 END,
                 strength ASC,
                 due_at ASC
        LIMIT ?
        ''',
        [nowMs, limit],
      );
      return rows.map((r) => LearnedWordModel.fromMap(r).toEntity()).toList();
    } on Object {
      throw const CacheException('Could not load practice words');
    }
  }

  Future<List<Exercise>> getMistakeExercises({int limit = 10}) async {
    try {
      final rows = await _db.rawQuery(
        '''
        SELECT e.id, e.lesson_id, e.position, e.type, e.data
        FROM ${DbTables.mistakes} m
        INNER JOIN ${DbTables.exercises} e ON e.id = m.exercise_id
        ORDER BY m.last_wrong_at DESC
        LIMIT ?
        ''',
        [limit],
      );
      return rows.map((r) => ExerciseModel.fromMap(r).toEntity()).toList();
    } on Object {
      throw const CacheException('Could not load recent mistakes');
    }
  }

  Future<void> recordLearnedWords(RecordLearnedWordsParams params) async {
    if (params.words.isEmpty) return;
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      await _db.transaction((txn) async {
        final batch = txn.batch();
        for (final word in params.words) {
          final id = _wordId(params.courseId, word.target);
          batch.insert(DbTables.words, {
            'id': id,
            'course_id': params.courseId,
            'target': word.target,
            'native': word.native,
            'strength': 0.25,
            'ease': Sm2Scheduler.defaultEase,
            'interval_days': 1,
            'repetitions': 0,
            'due_at': nowMs,
            'updated_at': nowMs,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        await batch.commit(noResult: true);
      });
      _notifier.notify(const {DbTables.words});
    } on Object {
      throw const CacheException('Could not save learned words');
    }
  }

  Future<LearnedWord> reviewWord(ReviewWordParams params) async {
    try {
      final now = _clock.now();
      final updated = await _db.transaction((txn) async {
        final rows = await txn.query(
          DbTables.words,
          where: 'id = ?',
          whereArgs: [params.wordId],
          limit: 1,
        );
        if (rows.isEmpty) {
          throw const CacheException('Word not found');
        }
        final current = LearnedWordModel.fromMap(rows.first).toEntity();
        final next = _scheduler.schedule(
          currentEase: current.ease,
          currentIntervalDays: current.intervalDays,
          currentRepetitions: current.repetitions,
          currentStrength: current.strength,
          quality: params.quality,
          now: now,
        );

        await txn.update(
          DbTables.words,
          {
            'strength': next.strength,
            'ease': next.ease,
            'interval_days': next.intervalDays,
            'repetitions': next.repetitions,
            'due_at': next.dueAt.millisecondsSinceEpoch,
            'updated_at': now.millisecondsSinceEpoch,
          },
          where: 'id = ?',
          whereArgs: [params.wordId],
        );

        return LearnedWord(
          id: current.id,
          courseId: current.courseId,
          target: current.target,
          native: current.native,
          strength: next.strength,
          ease: next.ease,
          intervalDays: next.intervalDays,
          repetitions: next.repetitions,
          dueAt: next.dueAt,
        );
      });
      _notifier.notify(const {DbTables.words});
      return updated;
    } on CacheException {
      rethrow;
    } on Object {
      throw const CacheException('Could not update word review');
    }
  }

  Future<void> recordMistake(RecordMistakeParams params) async {
    try {
      final nowMs = _clock.now().millisecondsSinceEpoch;
      await _db.rawInsert(
        '''
        INSERT INTO ${DbTables.mistakes}
          (exercise_id, lesson_id, course_id, wrong_count, last_wrong_at)
        VALUES (?, ?, ?, 1, ?)
        ON CONFLICT(exercise_id) DO UPDATE SET
          wrong_count = wrong_count + 1,
          last_wrong_at = excluded.last_wrong_at
        ''',
        [params.exerciseId, params.lessonId, params.courseId, nowMs],
      );
      _notifier.notify(const {DbTables.mistakes});
    } on Object {
      throw const CacheException('Could not record mistake');
    }
  }

  Future<void> clearMistake(String exerciseId) async {
    try {
      await _db.delete(
        DbTables.mistakes,
        where: 'exercise_id = ?',
        whereArgs: [exerciseId],
      );
      _notifier.notify(const {DbTables.mistakes});
    } on Object {
      throw const CacheException('Could not clear mistake');
    }
  }

  String _wordId(String courseId, String target) =>
      '${courseId}_${target.trim().toLowerCase()}';
}

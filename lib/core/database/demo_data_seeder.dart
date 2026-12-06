import 'package:lingo_leap/core/constants/db_tables.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:lingo_leap/features/practice/domain/services/sm2_scheduler.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:sqflite/sqflite.dart';

/// Seeds realistic showcase MVP state on first launch:
/// - Unit 1 of Spanish (5 lessons + checkpoint) completed
/// - 7-day streak & 7-day XP history sized to place the learner in Top 6 of Leagues
/// - 20+ learned Unit 1 vocabulary words (with varied SM-2 strengths) & 2 mistakes
class DemoDataSeeder {
  const DemoDataSeeder(
    this._db,
    this._prefs,
    this._notifier,
    this._clock,
    this._streakService,
    this._leagueRules,
    this._botSeeder,
  );

  final Database _db;
  final PreferencesService _prefs;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final StreakService _streakService;
  final LeagueRules _leagueRules;
  final LeagueBotSeeder _botSeeder;

  static const List<String> _unit1LessonIds = [
    'es_en.u1.l1',
    'es_en.u1.l2',
    'es_en.u1.l3',
    'es_en.u1.l4',
    'es_en.u1.l5',
    'es_en.u1.cp',
  ];

  static const List<
    (String target, String native, double strength, int dueOffsetDays)
  >
  _unit1Words = [
    ('Hola', 'Hello', 1.0, 6),
    ('Adiós', 'Goodbye', 0.9, 4),
    ('Buenos días', 'Good morning', 0.85, 3),
    ('Buenas tardes', 'Good afternoon', 0.75, 2),
    ('Buenas noches', 'Good night', 0.75, 2),
    ('Hasta luego', 'See you later', 0.65, 1),
    ('Por favor', 'Please', 0.9, 5),
    ('Muchas gracias', 'Thank you very much', 0.95, 6),
    ('De nada', 'You’re welcome', 0.6, 1),
    ('Lo siento', 'I’m sorry', 0.5, 0),
    ('Perdón', 'Excuse me', 0.45, 0),
    ('Me llamo Ana.', 'My name is Ana.', 0.8, 3),
    ('¿Cómo te llamas?', 'What’s your name?', 0.55, 0),
    ('Mucho gusto.', 'Nice to meet you.', 0.75, 2),
    ('¿Qué tal?', 'How’s it going?', 0.8, 2),
    ('¿Cómo estás?', 'How are you?', 0.85, 4),
    ('Muy bien, gracias.', 'Very well, thank you.', 0.7, 1),
    ('Soy de México.', 'I’m from Mexico.', 0.4, 0),
    ('¿De dónde eres?', 'Where are you from?', 0.35, 0),
    ('la mujer', 'the woman', 0.85, 3),
    ('el hombre', 'the man', 0.85, 3),
    ('el niño', 'the boy', 0.6, 0),
  ];

  Future<void> seedIfEmpty() async {
    final existing = await _db.query(
      DbTables.userStats,
      columns: ['id'],
      limit: 1,
    );
    if (existing.isNotEmpty) return;

    final now = _clock.now();
    final nowMs = now.millisecondsSinceEpoch;
    final todayKey = _streakService.localDateKey(now);
    final weekStartKey = _leagueRules.weekStartKey(now);

    // Choose weekly XP so the learner ranks cleanly in Top 6 (#4) against bots.
    final bots = _botSeeder.seedBots(weekStartKey: weekStartKey)
      ..sort((a, b) => b.weeklyXp.compareTo(a.weeklyXp));
    final targetWeeklyXp = bots.length >= 4 ? bots[3].weeklyXp + 15 : 260;

    final localNow = now.toLocal();
    final todayDate = DateTime(localNow.year, localNow.month, localNow.day);
    final days = List<DateTime>.generate(
      7,
      (i) => todayDate.subtract(Duration(days: 6 - i)),
    );
    final basePattern = [30, 45, 25, 55, 40, 60, 50];
    final xpByDate = <String, int>{};
    var currentWeekSum = 0;
    for (var i = 0; i < days.length; i++) {
      final key = _streakService.localDateKey(days[i]);
      xpByDate[key] = basePattern[i];
      if (key.compareTo(weekStartKey) >= 0) {
        currentWeekSum += basePattern[i];
      }
    }
    if (currentWeekSum < targetWeeklyXp) {
      xpByDate[todayKey] =
          (xpByDate[todayKey] ?? 0) + (targetWeeklyXp - currentWeekSum);
    }

    final totalXp = xpByDate.values.fold<int>(0, (a, b) => a + b) + 120;
    final joinedAtMs = now
        .subtract(const Duration(days: 12))
        .millisecondsSinceEpoch;

    await _db.transaction((txn) async {
      await txn.insert(DbTables.userStats, {
        'id': 'demo-user-1',
        'course_id': 'es_en',
        'learning_reason': 'travel',
        'start_level': 'scratch',
        'daily_goal': 'regular',
        'reminder_minutes': 19 * 60,
        'reminders_enabled': 0,
        'created_at': joinedAtMs,
        'updated_at': nowMs,
        'total_xp': totalXp,
        'gems': 145,
        'hearts': 5,
        'hearts_last_regen_at': null,
        'streak_current': 7,
        'streak_longest': 7,
        'streak_last_active_date': todayKey,
        'streak_freezes': 1,
      });

      final batch = txn.batch();
      for (var i = 0; i < _unit1LessonIds.length; i++) {
        final completedAt = now
            .subtract(Duration(days: _unit1LessonIds.length - i))
            .millisecondsSinceEpoch;
        batch.insert(DbTables.lessonProgress, {
          'lesson_id': _unit1LessonIds[i],
          'course_id': 'es_en',
          'started_at': completedAt - 180000,
          'completed_at': completedAt,
          'times_completed': 1,
          'updated_at': completedAt,
        });
      }

      for (final entry in xpByDate.entries) {
        batch.insert(DbTables.xpLog, {
          'date': entry.key,
          'xp': entry.value,
          'updated_at': nowMs,
        });
      }

      for (final (target, native, strength, offsetDays) in _unit1Words) {
        final dueAt = now
            .add(Duration(days: offsetDays))
            .millisecondsSinceEpoch;
        batch.insert(DbTables.words, {
          'id': 'es_en_${target.toLowerCase()}',
          'course_id': 'es_en',
          'target': target,
          'native': native,
          'strength': strength,
          'ease': Sm2Scheduler.defaultEase,
          'interval_days': offsetDays <= 0 ? 1 : offsetDays,
          'repetitions': strength >= 0.8 ? 3 : (strength >= 0.5 ? 2 : 1),
          'due_at': dueAt,
          'updated_at': nowMs,
        });
      }

      // Seed 2 recent mistakes from Unit 1 if those exercises exist.
      batch.insert(DbTables.mistakes, {
        'exercise_id': 'es_en.u1.l1.e06',
        'lesson_id': 'es_en.u1.l1',
        'course_id': 'es_en',
        'wrong_count': 1,
        'last_wrong_at': nowMs - 3600000,
      });
      batch.insert(DbTables.mistakes, {
        'exercise_id': 'es_en.u1.l2.e06',
        'lesson_id': 'es_en.u1.l2',
        'course_id': 'es_en',
        'wrong_count': 1,
        'last_wrong_at': nowMs - 7200000,
      });

      await batch.commit(noResult: true);
    });

    await _prefs.setOnboardingSeen(true);
    _notifier.notify(const {
      DbTables.userStats,
      DbTables.lessonProgress,
      DbTables.xpLog,
      DbTables.words,
      DbTables.mistakes,
    });
  }
}

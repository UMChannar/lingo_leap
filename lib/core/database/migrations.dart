abstract final class Migrations {
  static const Map<int, List<String>> all = {
    1: [
      '''
CREATE TABLE user_stats (
  id TEXT PRIMARY KEY,
  course_id TEXT NOT NULL,
  learning_reason TEXT NOT NULL,
  start_level TEXT NOT NULL,
  daily_goal TEXT NOT NULL,
  reminder_minutes INTEGER NOT NULL,
  reminders_enabled INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
    ],
    2: [
      '''
CREATE TABLE units (
  id TEXT PRIMARY KEY,
  course_id TEXT NOT NULL,
  position INTEGER NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  color TEXT NOT NULL,
  guidebook TEXT NOT NULL
)''',
      'CREATE INDEX idx_units_course_position ON units (course_id, position)',
      '''
CREATE TABLE lessons (
  id TEXT PRIMARY KEY,
  unit_id TEXT NOT NULL REFERENCES units (id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  kind TEXT NOT NULL,
  title TEXT NOT NULL
)''',
      'CREATE INDEX idx_lessons_unit_position ON lessons (unit_id, position)',
      '''
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  lesson_id TEXT NOT NULL REFERENCES lessons (id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  type TEXT NOT NULL,
  data TEXT NOT NULL
)''',
      'CREATE INDEX idx_exercises_lesson_position ON exercises (lesson_id, position)',
      '''
CREATE TABLE content_meta (
  course_id TEXT PRIMARY KEY,
  content_version INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
      // No foreign key to lessons on purpose: re-seeding deletes and reinserts
      // lessons, and a cascade would wipe the learner's progress.
      '''
CREATE TABLE lesson_progress (
  lesson_id TEXT PRIMARY KEY,
  course_id TEXT NOT NULL,
  started_at INTEGER,
  completed_at INTEGER,
  times_completed INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL
)''',
      'CREATE INDEX idx_lesson_progress_course ON lesson_progress (course_id)',
    ],
    3: [
      'ALTER TABLE user_stats ADD COLUMN total_xp INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE user_stats ADD COLUMN gems INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE user_stats ADD COLUMN hearts INTEGER NOT NULL DEFAULT 5',
      'ALTER TABLE user_stats ADD COLUMN hearts_last_regen_at INTEGER',
      'ALTER TABLE user_stats ADD COLUMN streak_current INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE user_stats ADD COLUMN streak_longest INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE user_stats ADD COLUMN streak_last_active_date TEXT',
      'ALTER TABLE user_stats ADD COLUMN streak_freezes INTEGER NOT NULL DEFAULT 0',
      '''
CREATE TABLE xp_log (
  date TEXT PRIMARY KEY,
  xp INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL
)''',
    ],
    4: [
      '''
CREATE TABLE words (
  id TEXT PRIMARY KEY,
  course_id TEXT NOT NULL,
  target TEXT NOT NULL,
  native TEXT NOT NULL,
  strength REAL NOT NULL DEFAULT 0.25,
  ease REAL NOT NULL DEFAULT 2.5,
  interval_days INTEGER NOT NULL DEFAULT 1,
  repetitions INTEGER NOT NULL DEFAULT 0,
  due_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
      'CREATE INDEX idx_words_course_due ON words (course_id, due_at)',
      '''
CREATE TABLE mistakes (
  exercise_id TEXT PRIMARY KEY,
  lesson_id TEXT NOT NULL,
  course_id TEXT NOT NULL,
  wrong_count INTEGER NOT NULL DEFAULT 1,
  last_wrong_at INTEGER NOT NULL
)''',
      'CREATE INDEX idx_mistakes_course_time ON mistakes (course_id, last_wrong_at DESC)',
    ],
  };

  static int get latestVersion => all.keys.reduce((a, b) => a > b ? a : b);
}

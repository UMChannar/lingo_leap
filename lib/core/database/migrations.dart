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
  };

  static int get latestVersion => all.keys.reduce((a, b) => a > b ? a : b);
}

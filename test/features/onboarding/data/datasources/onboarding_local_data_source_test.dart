import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:lingo_leap/features/onboarding/data/models/learning_preferences_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class _MockPrefs extends Mock implements PreferencesService {}

class _FixedClock implements Clock {
  _FixedClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

void main() {
  sqfliteFfiInit();

  const model = LearningPreferencesModel(
    courseId: 'es_en',
    learningReason: 'travel',
    startLevel: 'scratch',
    dailyGoal: 'regular',
    reminderMinutes: 1140,
    remindersEnabled: false,
  );

  late Database db;
  late _MockPrefs prefs;
  late _FixedClock clock;
  late OnboardingLocalDataSource source;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    prefs = _MockPrefs();
    when(() => prefs.setOnboardingSeen(any())).thenAnswer((_) async {});
    clock = _FixedClock(DateTime.utc(2026, 1, 1));
    source = OnboardingLocalDataSource(db, prefs, const Uuid(), clock);
  });

  tearDown(() async {
    if (db.isOpen) await db.close();
  });

  test('first save inserts one row and sets the flag', () async {
    await source.saveAndMarkComplete(model);
    final rows = await db.query('user_stats');
    expect(rows, hasLength(1));
    expect(rows.first['course_id'], 'es_en');
    expect(rows.first['created_at'], clock.current.millisecondsSinceEpoch);
    verify(() => prefs.setOnboardingSeen(true)).called(1);
  });

  test('second save updates the same row', () async {
    await source.saveAndMarkComplete(model);
    final first = (await db.query('user_stats')).first;
    clock.current = DateTime.utc(2026, 1, 2);
    await source.saveAndMarkComplete(model);
    final rows = await db.query('user_stats');
    expect(rows, hasLength(1));
    expect(rows.first['id'], first['id']);
    expect(rows.first['created_at'], first['created_at']);
    expect(rows.first['updated_at'], isNot(first['updated_at']));
  });

  test('closed database throws CacheException and leaves the flag', () async {
    await db.close();
    await expectLater(
      source.saveAndMarkComplete(model),
      throwsA(isA<CacheException>()),
    );
    verifyNever(() => prefs.setOnboardingSeen(any()));
  });

  test('isOnboardingComplete reads the flag', () {
    when(() => prefs.onboardingSeen).thenReturn(true);
    expect(source.isOnboardingComplete(), isTrue);
  });

  test('readPreferences returns null when nothing is saved', () async {
    expect(await source.readPreferences(), isNull);
  });

  test('readPreferences returns the saved row', () async {
    await source.saveAndMarkComplete(model);
    expect(await source.readPreferences(), model);
  });

  test('readPreferences throws CacheException on a closed database', () async {
    await db.close();
    await expectLater(source.readPreferences(), throwsA(isA<CacheException>()));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/storage/first_run_cleanup.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/storage/secure_storage_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockPrefs extends Mock implements PreferencesService {}

class _MockSecure extends Mock implements SecureStorageService {}

void main() {
  late _MockPrefs prefs;
  late _MockSecure secure;
  late FirstRunCleanup cleanup;

  setUp(() {
    prefs = _MockPrefs();
    secure = _MockSecure();
    cleanup = FirstRunCleanup(prefs, secure);
    when(() => prefs.setFirstRunDone()).thenAnswer((_) async {});
    when(() => secure.deleteAll()).thenAnswer((_) async {});
  });

  test('does nothing when first run is already done', () async {
    when(() => prefs.firstRunDone).thenReturn(true);
    await cleanup.run();
    verifyNever(() => secure.deleteAll());
    verifyNever(() => prefs.setFirstRunDone());
  });

  test('wipes secure storage then sets the flag on first run', () async {
    when(() => prefs.firstRunDone).thenReturn(false);
    await cleanup.run();
    verifyInOrder([() => secure.deleteAll(), () => prefs.setFirstRunDone()]);
  });

  test('does not set the flag or rethrow when the wipe fails', () async {
    when(() => prefs.firstRunDone).thenReturn(false);
    when(() => secure.deleteAll()).thenThrow(StateError('boom'));
    await cleanup.run();
    verifyNever(() => prefs.setFirstRunDone());
  });
}

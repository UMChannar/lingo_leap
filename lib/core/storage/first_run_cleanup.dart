import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/storage/secure_storage_service.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';

class FirstRunCleanup {
  const FirstRunCleanup(this._prefs, this._secureStorage);

  final PreferencesService _prefs;
  final SecureStorageService _secureStorage;

  Future<void> run() async {
    if (_prefs.firstRunDone) return;
    try {
      await _secureStorage.deleteAll();
      await _prefs.setFirstRunDone();
    } catch (e, st) {
      AppLogger.error('First-run secure storage wipe failed', e, st);
    }
  }
}

import 'package:lingo_leap/core/storage/preference_keys.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesServiceImpl implements PreferencesService {
  PreferencesServiceImpl._(this._prefs);

  static Future<PreferencesServiceImpl> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: PreferenceKeys.all,
      ),
    );
    return PreferencesServiceImpl._(prefs);
  }

  final SharedPreferencesWithCache _prefs;

  @override
  bool get onboardingSeen =>
      _prefs.getBool(PreferenceKeys.onboardingSeen) ?? false;

  @override
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(PreferenceKeys.onboardingSeen, value);

  @override
  bool get firstRunDone => _prefs.getBool(PreferenceKeys.firstRunDone) ?? false;

  @override
  Future<void> setFirstRunDone() =>
      _prefs.setBool(PreferenceKeys.firstRunDone, true);

  @override
  DateTime? get speakDisabledUntil {
    final ms = _prefs.getInt(PreferenceKeys.speakDisabledUntil);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  @override
  Future<void> setSpeakDisabledUntil(DateTime? value) {
    if (value == null) {
      return _prefs.remove(PreferenceKeys.speakDisabledUntil);
    }
    return _prefs.setInt(
      PreferenceKeys.speakDisabledUntil,
      value.toUtc().millisecondsSinceEpoch,
    );
  }
}

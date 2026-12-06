abstract interface class PreferencesService {
  bool get onboardingSeen;
  Future<void> setOnboardingSeen(bool value);
  bool get firstRunDone;
  Future<void> setFirstRunDone();
  DateTime? get speakDisabledUntil;
  Future<void> setSpeakDisabledUntil(DateTime? value);
}

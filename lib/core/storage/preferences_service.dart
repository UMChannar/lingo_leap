abstract interface class PreferencesService {
  bool get onboardingSeen;
  Future<void> setOnboardingSeen(bool value);
  bool get firstRunDone;
  Future<void> setFirstRunDone();
  DateTime? get speakDisabledUntil;
  Future<void> setSpeakDisabledUntil(DateTime? value);
  String get themeMode;
  Future<void> setThemeMode(String value);
  bool get soundEffectsEnabled;
  Future<void> setSoundEffectsEnabled(bool value);
  bool get speakingExercisesEnabled;
  Future<void> setSpeakingExercisesEnabled(bool value);
  bool get listeningExercisesEnabled;
  Future<void> setListeningExercisesEnabled(bool value);
}

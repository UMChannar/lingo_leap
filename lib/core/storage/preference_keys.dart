abstract final class PreferenceKeys {
  static const String onboardingSeen = 'onboarding_seen';
  static const String firstRunDone = 'first_run_done';
  static const String speakDisabledUntil = 'speak_disabled_until';
  static const String themeMode = 'theme_mode';
  static const String soundEffectsEnabled = 'sound_effects_enabled';
  static const String speakingExercisesEnabled = 'speaking_exercises_enabled';
  static const String listeningExercisesEnabled = 'listening_exercises_enabled';

  static const Set<String> all = {
    onboardingSeen,
    firstRunDone,
    speakDisabledUntil,
    themeMode,
    soundEffectsEnabled,
    speakingExercisesEnabled,
    listeningExercisesEnabled,
  };
}

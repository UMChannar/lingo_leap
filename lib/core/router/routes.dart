abstract final class Routes {
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String learn = '/learn';
  static const String practice = '/practice';
  static const String leagues = '/leagues';
  static const String profile = '/profile';

  /// Child segments under [learn].
  static const String lessonSegment = 'lesson/:lessonId';
  static const String guidebookSegment = 'unit/:unitId/guidebook';

  static const String welcomeName = 'welcome';
  static const String onboardingName = 'onboarding';
  static const String learnName = 'learn';
  static const String practiceName = 'practice';
  static const String leaguesName = 'leagues';
  static const String profileName = 'profile';
  static const String lessonName = 'lesson';
  static const String guidebookName = 'guidebook';

  static const String lessonIdParam = 'lessonId';
  static const String unitIdParam = 'unitId';
}

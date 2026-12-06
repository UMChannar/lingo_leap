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

  /// Child segments under [practice].
  static const String practiceSessionSegment = 'session';
  static const String mistakesReviewSegment = 'mistakes';
  static const String vocabularySegment = 'vocabulary';

  /// Child segments under [profile].
  static const String settingsSegment = 'settings';

  static const String welcomeName = 'welcome';
  static const String onboardingName = 'onboarding';
  static const String learnName = 'learn';
  static const String practiceName = 'practice';
  static const String practiceSessionName = 'practice_session';
  static const String mistakesReviewName = 'mistakes_review';
  static const String vocabularyName = 'vocabulary';
  static const String leaguesName = 'leagues';
  static const String profileName = 'profile';
  static const String settingsName = 'settings';
  static const String lessonName = 'lesson';
  static const String guidebookName = 'guidebook';

  static const String lessonIdParam = 'lessonId';
  static const String unitIdParam = 'unitId';
}

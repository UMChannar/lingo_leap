import 'package:lingo_leap/core/router/routes.dart';

String? resolveRedirect({
  required bool onboardingComplete,
  required String location,
}) {
  final inOnboarding =
      location == Routes.welcome || location == Routes.onboarding;
  if (!onboardingComplete && !inOnboarding) return Routes.welcome;
  if (onboardingComplete && inOnboarding) return Routes.learn;
  return null;
}

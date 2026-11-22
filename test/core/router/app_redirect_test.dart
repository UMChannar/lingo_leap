import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/router/app_redirect.dart';
import 'package:lingo_leap/core/router/routes.dart';

void main() {
  const cases = <(bool, String, String?)>[
    (false, Routes.welcome, null),
    (false, Routes.onboarding, null),
    (false, Routes.learn, Routes.welcome),
    (false, Routes.practice, Routes.welcome),
    (false, Routes.leagues, Routes.welcome),
    (false, Routes.profile, Routes.welcome),
    (true, Routes.welcome, Routes.learn),
    (true, Routes.onboarding, Routes.learn),
    (true, Routes.learn, null),
    (true, Routes.practice, null),
    (true, Routes.leagues, null),
    (true, Routes.profile, null),
  ];

  for (final (complete, location, expected) in cases) {
    test('complete=$complete at $location -> $expected', () {
      expect(
        resolveRedirect(onboardingComplete: complete, location: location),
        expected,
      );
    });
  }
}

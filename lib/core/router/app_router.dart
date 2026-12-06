import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/router/app_redirect.dart';
import 'package:lingo_leap/core/router/go_router_refresh_stream.dart';
import 'package:lingo_leap/core/router/routes.dart';
import 'package:lingo_leap/core/widgets/app_shell.dart';
import 'package:lingo_leap/features/course/presentation/pages/guidebook_page.dart';
import 'package:lingo_leap/features/course/presentation/pages/learning_path_page.dart';
import 'package:lingo_leap/features/leagues/presentation/pages/leagues_page.dart';
import 'package:lingo_leap/features/lesson/presentation/pages/lesson_page.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lingo_leap/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:lingo_leap/features/practice/presentation/pages/mistakes_review_page.dart';
import 'package:lingo_leap/features/practice/presentation/pages/practice_page.dart';
import 'package:lingo_leap/features/practice/presentation/pages/practice_session_page.dart';
import 'package:lingo_leap/features/practice/presentation/pages/vocabulary_page.dart';
import 'package:lingo_leap/features/profile/presentation/pages/profile_page.dart';
import 'package:lingo_leap/features/settings/presentation/pages/settings_page.dart';

GoRouter createAppRouter(OnboardingStatusCubit status) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.learn,
    refreshListenable: GoRouterRefreshStream(status.stream),
    redirect: (context, state) => resolveRedirect(
      onboardingComplete: status.state.isComplete,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: Routes.welcome,
        name: Routes.welcomeName,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: Routes.onboarding,
        name: Routes.onboardingName,
        builder: (context, state) => const OnboardingPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                name: Routes.learnName,
                builder: (context, state) => const LearningPathPage(),
                routes: [
                  GoRoute(
                    path: Routes.lessonSegment,
                    name: Routes.lessonName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => LessonPage(
                      lessonId: state.pathParameters[Routes.lessonIdParam]!,
                    ),
                  ),
                  GoRoute(
                    path: Routes.guidebookSegment,
                    name: Routes.guidebookName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => GuidebookPage(
                      unitId: state.pathParameters[Routes.unitIdParam]!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.practice,
                name: Routes.practiceName,
                builder: (context, state) => const PracticePage(),
                routes: [
                  GoRoute(
                    path: Routes.practiceSessionSegment,
                    name: Routes.practiceSessionName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const PracticeSessionPage(),
                  ),
                  GoRoute(
                    path: Routes.mistakesReviewSegment,
                    name: Routes.mistakesReviewName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const MistakesReviewPage(),
                  ),
                  GoRoute(
                    path: Routes.vocabularySegment,
                    name: Routes.vocabularyName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const VocabularyPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.leagues,
                name: Routes.leaguesName,
                builder: (context, state) => const LeaguesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                name: Routes.profileName,
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: Routes.settingsSegment,
                    name: Routes.settingsName,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const SettingsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

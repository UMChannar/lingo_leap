import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/profile/domain/entities/achievement_progress.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';
import 'package:lingo_leap/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:lingo_leap/features/profile/presentation/pages/profile_page.dart';

import '../../../../helpers/pump_app.dart';

class _MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  testWidgets(
    'ProfileScreen renders stats, 7-day chart and achievements in light & dark',
    (tester) async {
      final cubit = _MockProfileCubit();
      final state = ProfileState(
        status: ProfileStatus.success,
        summary: ProfileSummary(
          joinedAt: DateTime.utc(2026, 3, 1),
          courseId: 'es_en',
          totalXp: 240,
          streakCurrent: 4,
          streakLongest: 4,
          gems: 55,
          lessonsCompleted: 3,
          wordsLearned: 18,
          leagueTier: LeagueTier.silver,
          last7DaysXp: const [
            DailyXpPoint(dateKey: '2026-03-05', weekday: 4, xp: 20),
            DailyXpPoint(dateKey: '2026-03-06', weekday: 5, xp: 40),
            DailyXpPoint(dateKey: '2026-03-07', weekday: 6, xp: 0),
            DailyXpPoint(dateKey: '2026-03-08', weekday: 7, xp: 30),
            DailyXpPoint(dateKey: '2026-03-09', weekday: 1, xp: 50),
            DailyXpPoint(dateKey: '2026-03-10', weekday: 2, xp: 60),
            DailyXpPoint(dateKey: '2026-03-11', weekday: 3, xp: 40),
          ],
          achievements: const [
            AchievementProgress(
              id: AchievementId.firstLesson,
              current: 1,
              target: 1,
            ),
            AchievementProgress(
              id: AchievementId.streak7,
              current: 4,
              target: 7,
            ),
          ],
        ),
      );
      whenListen(
        cubit,
        const Stream<ProfileState>.empty(),
        initialState: state,
      );

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpApp(
          const ProfileScreen(),
          providers: [BlocProvider<ProfileCubit>.value(value: cubit)],
          theme: theme,
          surfaceSize: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.text('Guest Learner'), findsOneWidget);
        expect(find.text('XP (Last 7 days)'), findsOneWidget);
        expect(find.text('First Steps'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}

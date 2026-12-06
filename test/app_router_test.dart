import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/router/app_router.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/core/widgets/app_nav_item.dart';
import 'package:lingo_leap/core/widgets/loading_view.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_bloc.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_state.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/presentation/bloc/league_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_state.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_cubit.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';
import 'package:lingo_leap/l10n/app_localizations.dart';

class _MockStatusCubit extends MockCubit<OnboardingStatusState>
    implements OnboardingStatusCubit {}

class _MockPathBloc extends MockBloc<PathEvent, PathState>
    implements PathBloc {}

class _MockProgressCubit extends MockCubit<ProgressState>
    implements ProgressCubit {}

class _MockLeagueCubit extends MockCubit<LeagueState> implements LeagueCubit {}

void main() {
  setUp(() {
    final pathBloc = _MockPathBloc();
    whenListen(
      pathBloc,
      const Stream<PathState>.empty(),
      initialState: const PathState(status: PathStatus.loading),
    );
    sl.registerFactory<PathBloc>(() => pathBloc);

    final progressCubit = _MockProgressCubit();
    whenListen(
      progressCubit,
      const Stream<ProgressState>.empty(),
      initialState: const ProgressState(status: ProgressStatus.loading),
    );
    sl.registerFactory<ProgressCubit>(() => progressCubit);

    final leagueCubit = _MockLeagueCubit();
    whenListen(
      leagueCubit,
      const Stream<LeagueState>.empty(),
      initialState: const LeagueState(
        status: LeagueStatus.success,
        standings: LeagueStandings(
          tier: LeagueTier.bronze,
          weekStartDate: '2026-03-09',
          userRank: 1,
          userZone: LeagueZone.promotion,
          members: [
            LeagueMember(
              id: 'current_user',
              name: 'You',
              initials: 'YOU',
              weeklyXp: 40,
              isCurrentUser: true,
            ),
          ],
        ),
      ),
    );
    sl.registerFactory<LeagueCubit>(() => leagueCubit);
  });

  tearDown(sl.reset);

  Future<void> pumpRouter(WidgetTester tester, {required bool complete}) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final status = _MockStatusCubit();
    whenListen(
      status,
      const Stream<OnboardingStatusState>.empty(),
      initialState: OnboardingStatusState(
        status: OnboardingStatusStatus.success,
        isComplete: complete,
      ),
    );
    await tester.pumpWidget(
      BlocProvider<OnboardingStatusCubit>.value(
        value: status,
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: createAppRouter(status),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('onboarded users land on the Learn tab with 4 tabs', (
    tester,
  ) async {
    await pumpRouter(tester, complete: true);
    expect(find.byType(LoadingView), findsOneWidget);
    expect(find.byType(AppNavItem), findsNWidgets(4));

    await tester.tap(find.text('Leagues'));
    await tester.pumpAndSettle();
    expect(find.text('Bronze League'), findsOneWidget);
  });

  testWidgets('users who have not onboarded see Welcome', (tester) async {
    await pumpRouter(tester, complete: false);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.byType(AppNavItem), findsNothing);
  });
}

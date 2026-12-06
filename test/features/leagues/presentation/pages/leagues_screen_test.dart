import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/theme/app_theme.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_member.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_tier.dart';
import 'package:lingo_leap/features/leagues/presentation/bloc/league_cubit.dart';
import 'package:lingo_leap/features/leagues/presentation/pages/leagues_page.dart';

import '../../../../helpers/pump_app.dart';

class _MockLeagueCubit extends MockCubit<LeagueState> implements LeagueCubit {}

void main() {
  testWidgets(
    'LeaguesScreen renders tier header, promotion zone and user row at 360dp',
    (tester) async {
      final cubit = _MockLeagueCubit();
      const state = LeagueState(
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
              weeklyXp: 150,
              isCurrentUser: true,
            ),
            LeagueMember(
              id: 'bot_0',
              name: 'Sofia M.',
              initials: 'SM',
              weeklyXp: 120,
            ),
          ],
        ),
      );
      whenListen(cubit, const Stream<LeagueState>.empty(), initialState: state);

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpApp(
          const LeaguesScreen(),
          providers: [BlocProvider<LeagueCubit>.value(value: cubit)],
          theme: theme,
          surfaceSize: const Size(360, 780),
          textScale: 1.3,
        );
        expect(find.text('Bronze League'), findsOneWidget);
        expect(find.text('You are #1 this week'), findsOneWidget);
        expect(find.text('Sofia M.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
}

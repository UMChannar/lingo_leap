import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/leagues/domain/entities/league_standings.dart';
import 'package:lingo_leap/features/leagues/domain/usecases/watch_league_standings.dart';

enum LeagueStatus { initial, loading, success, failure }

final class LeagueState extends Equatable {
  const LeagueState({
    this.status = LeagueStatus.initial,
    this.standings,
    this.failure,
  });

  final LeagueStatus status;
  final LeagueStandings? standings;
  final Failure? failure;

  @override
  List<Object?> get props => [status, standings, failure];
}

class LeagueCubit extends Cubit<LeagueState> {
  LeagueCubit(this._watchStandings) : super(const LeagueState());

  final WatchLeagueStandings _watchStandings;
  StreamSubscription<Result<LeagueStandings>>? _subscription;

  void start() {
    emit(const LeagueState(status: LeagueStatus.loading));
    _subscription?.cancel();
    _subscription = _watchStandings(const NoParams()).listen((result) {
      if (isClosed) return;
      emit(switch (result) {
        Ok(:final value) => LeagueState(
          status: LeagueStatus.success,
          standings: value,
        ),
        Err(:final failure) => LeagueState(
          status: LeagueStatus.failure,
          failure: failure,
        ),
      });
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

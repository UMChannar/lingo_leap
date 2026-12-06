import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_practice_overview.dart';

enum PracticeHubStatus { initial, loading, success, empty, failure }

final class PracticeHubState extends Equatable {
  const PracticeHubState({
    this.status = PracticeHubStatus.initial,
    this.overview,
    this.failure,
  });

  final PracticeHubStatus status;
  final PracticeOverview? overview;
  final Failure? failure;

  @override
  List<Object?> get props => [status, overview, failure];
}

class PracticeHubCubit extends Cubit<PracticeHubState> {
  PracticeHubCubit(this._watchOverview) : super(const PracticeHubState());

  final WatchPracticeOverview _watchOverview;
  StreamSubscription<Result<PracticeOverview>>? _subscription;

  void start() {
    emit(const PracticeHubState(status: PracticeHubStatus.loading));
    _subscription?.cancel();
    _subscription = _watchOverview(const NoParams()).listen((result) {
      if (isClosed) return;
      emit(switch (result) {
        Ok(:final value) => PracticeHubState(
          status: value.hasAnythingToPractice
              ? PracticeHubStatus.success
              : PracticeHubStatus.empty,
          overview: value,
        ),
        Err(:final failure) => PracticeHubState(
          status: PracticeHubStatus.failure,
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

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:lingo_leap/features/progress/domain/services/hearts_calculator.dart';
import 'package:lingo_leap/features/progress/domain/usecases/buy_streak_freeze.dart';
import 'package:lingo_leap/features/progress/domain/usecases/get_user_progress.dart';
import 'package:lingo_leap/features/progress/domain/usecases/refill_hearts_with_gems.dart';
import 'package:lingo_leap/features/progress/domain/usecases/watch_user_progress.dart';
import 'package:lingo_leap/features/progress/presentation/bloc/progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit(
    this._watchProgress,
    this._getProgress,
    this._refillHearts,
    this._buyStreakFreeze,
    this._heartsCalculator,
    this._clock,
  ) : super(const ProgressState());

  final WatchUserProgress _watchProgress;
  final GetUserProgress _getProgress;
  final RefillHeartsWithGems _refillHearts;
  final BuyStreakFreeze _buyStreakFreeze;
  final HeartsCalculator _heartsCalculator;
  final Clock _clock;

  StreamSubscription<Result<UserProgress>>? _subscription;
  Timer? _regenTimer;

  void start() {
    emit(state.copyWith(status: ProgressStatus.loading));
    _subscription?.cancel();
    _subscription = _watchProgress(const NoParams()).listen((result) {
      if (isClosed) return;
      switch (result) {
        case Ok(:final value):
          final nextIn = _heartsCalculator.nextRegenIn(
            hearts: value.hearts,
            lastRegenAt: value.heartsLastRegenAt,
            now: _clock.now(),
          );
          _syncTimer(nextIn != null);
          emit(
            state.copyWith(
              status: ProgressStatus.success,
              progress: value,
              nextHeartIn: nextIn,
              actionFailure: null,
            ),
          );
        case Err(:final failure):
          _syncTimer(false);
          emit(
            state.copyWith(
              status: ProgressStatus.failure,
              actionFailure: failure,
            ),
          );
      }
    });
  }

  Future<bool> refillHearts() async {
    if (state.isBusy) return false;
    emit(state.copyWith(isBusy: true, actionFailure: null));
    final result = await _refillHearts(const NoParams());
    if (isClosed) return false;
    return switch (result) {
      Ok(:final value) => _emitShopSuccess(value),
      Err(:final failure) => _emitShopFailure(failure),
    };
  }

  Future<bool> buyStreakFreeze() async {
    if (state.isBusy) return false;
    emit(state.copyWith(isBusy: true, actionFailure: null));
    final result = await _buyStreakFreeze(const NoParams());
    if (isClosed) return false;
    return switch (result) {
      Ok(:final value) => _emitShopSuccess(value),
      Err(:final failure) => _emitShopFailure(failure),
    };
  }

  bool _emitShopSuccess(UserProgress value) {
    final nextIn = _heartsCalculator.nextRegenIn(
      hearts: value.hearts,
      lastRegenAt: value.heartsLastRegenAt,
      now: _clock.now(),
    );
    _syncTimer(nextIn != null);
    emit(
      state.copyWith(
        status: ProgressStatus.success,
        progress: value,
        nextHeartIn: nextIn,
        actionFailure: null,
        isBusy: false,
      ),
    );
    return true;
  }

  bool _emitShopFailure(Failure failure) {
    emit(state.copyWith(actionFailure: failure, isBusy: false));
    return false;
  }

  void _syncTimer(bool shouldRun) {
    if (shouldRun) {
      _regenTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        _onTick();
      });
    } else {
      _regenTimer?.cancel();
      _regenTimer = null;
    }
  }

  void _onTick() {
    if (isClosed) return;
    final current = state.progress;
    if (current == null || current.hearts >= HeartsCalculator.maxHearts) {
      _syncTimer(false);
      return;
    }
    final remaining = _heartsCalculator.nextRegenIn(
      hearts: current.hearts,
      lastRegenAt: current.heartsLastRegenAt,
      now: _clock.now(),
    );
    if (remaining == null || remaining == Duration.zero) {
      unawaited(_refreshAfterRegen());
      return;
    }
    emit(state.copyWith(nextHeartIn: remaining));
  }

  Future<void> _refreshAfterRegen() async {
    final result = await _getProgress(const NoParams());
    if (isClosed) return;
    if (result case Ok(:final value)) {
      final nextIn = _heartsCalculator.nextRegenIn(
        hearts: value.hearts,
        lastRegenAt: value.heartsLastRegenAt,
        now: _clock.now(),
      );
      _syncTimer(nextIn != null);
      emit(
        state.copyWith(
          status: ProgressStatus.success,
          progress: value,
          nextHeartIn: nextIn,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _regenTimer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}

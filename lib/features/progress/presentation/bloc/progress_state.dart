import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';

enum ProgressStatus { initial, loading, success, failure }

const Object _unset = Object();

final class ProgressState extends Equatable {
  const ProgressState({
    this.status = ProgressStatus.initial,
    this.progress,
    this.nextHeartIn,
    this.actionFailure,
    this.isBusy = false,
  });

  final ProgressStatus status;
  final UserProgress? progress;
  final Duration? nextHeartIn;
  final Failure? actionFailure;
  final bool isBusy;

  ProgressState copyWith({
    ProgressStatus? status,
    Object? progress = _unset,
    Object? nextHeartIn = _unset,
    Object? actionFailure = _unset,
    bool? isBusy,
  }) {
    return ProgressState(
      status: status ?? this.status,
      progress: identical(progress, _unset)
          ? this.progress
          : progress as UserProgress?,
      nextHeartIn: identical(nextHeartIn, _unset)
          ? this.nextHeartIn
          : nextHeartIn as Duration?,
      actionFailure: identical(actionFailure, _unset)
          ? this.actionFailure
          : actionFailure as Failure?,
      isBusy: isBusy ?? this.isBusy,
    );
  }

  @override
  List<Object?> get props => [
    status,
    progress,
    nextHeartIn,
    actionFailure,
    isBusy,
  ];
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';
import 'package:lingo_leap/features/profile/domain/usecases/watch_profile_summary.dart';

enum ProfileStatus { initial, loading, success, failure }

final class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.summary,
    this.failure,
  });

  final ProfileStatus status;
  final ProfileSummary? summary;
  final Failure? failure;

  @override
  List<Object?> get props => [status, summary, failure];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._watchProfile) : super(const ProfileState());

  final WatchProfileSummary _watchProfile;
  StreamSubscription<Result<ProfileSummary>>? _subscription;

  void start() {
    emit(const ProfileState(status: ProfileStatus.loading));
    _subscription?.cancel();
    _subscription = _watchProfile(const NoParams()).listen((result) {
      if (isClosed) return;
      emit(switch (result) {
        Ok(:final value) => ProfileState(
          status: ProfileStatus.success,
          summary: value,
        ),
        Err(:final failure) => ProfileState(
          status: ProfileStatus.failure,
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

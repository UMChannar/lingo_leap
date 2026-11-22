import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/check_onboarding_status.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_state.dart';

class OnboardingStatusCubit extends Cubit<OnboardingStatusState> {
  OnboardingStatusCubit(this._checkStatus)
    : super(const OnboardingStatusState());

  final CheckOnboardingStatus _checkStatus;

  Future<void> check() async {
    emit(state.copyWith(status: OnboardingStatusStatus.loading));
    switch (await _checkStatus(const NoParams())) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: OnboardingStatusStatus.success,
            isComplete: value,
          ),
        );
      case Err(:final failure):
        AppLogger.warning('Could not read onboarding status');
        emit(
          state.copyWith(
            status: OnboardingStatusStatus.failure,
            isComplete: false,
            failure: failure,
          ),
        );
    }
  }
}

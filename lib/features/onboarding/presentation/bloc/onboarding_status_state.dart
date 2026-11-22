import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/failures.dart';

enum OnboardingStatusStatus { initial, loading, success, failure }

final class OnboardingStatusState extends Equatable {
  const OnboardingStatusState({
    this.status = OnboardingStatusStatus.initial,
    this.isComplete = false,
    this.failure,
  });

  final OnboardingStatusStatus status;
  final bool isComplete;
  final Failure? failure;

  OnboardingStatusState copyWith({
    OnboardingStatusStatus? status,
    bool? isComplete,
    Failure? failure,
  }) {
    return OnboardingStatusState(
      status: status ?? this.status,
      isComplete: isComplete ?? this.isComplete,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, isComplete, failure];
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/check_onboarding_status.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockCheck extends Mock implements CheckOnboardingStatus {}

void main() {
  late _MockCheck check;

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() => check = _MockCheck());

  blocTest<OnboardingStatusCubit, OnboardingStatusState>(
    'complete -> isComplete true',
    build: () => OnboardingStatusCubit(check),
    setUp: () =>
        when(() => check(any())).thenAnswer((_) async => const Ok(true)),
    act: (c) => c.check(),
    expect: () => const [
      OnboardingStatusState(status: OnboardingStatusStatus.loading),
      OnboardingStatusState(
        status: OnboardingStatusStatus.success,
        isComplete: true,
      ),
    ],
  );

  blocTest<OnboardingStatusCubit, OnboardingStatusState>(
    'not complete -> isComplete false',
    build: () => OnboardingStatusCubit(check),
    setUp: () =>
        when(() => check(any())).thenAnswer((_) async => const Ok(false)),
    act: (c) => c.check(),
    expect: () => const [
      OnboardingStatusState(status: OnboardingStatusStatus.loading),
      OnboardingStatusState(status: OnboardingStatusStatus.success),
    ],
  );

  blocTest<OnboardingStatusCubit, OnboardingStatusState>(
    'failure -> isComplete false',
    build: () => OnboardingStatusCubit(check),
    setUp: () =>
        when(() => check(any()))
            .thenAnswer((_) async => const Err(CacheFailure('x'))),
    act: (c) => c.check(),
    expect: () => const [
      OnboardingStatusState(status: OnboardingStatusStatus.loading),
      OnboardingStatusState(
        status: OnboardingStatusStatus.failure,
        failure: CacheFailure('x'),
      ),
    ],
  );
}

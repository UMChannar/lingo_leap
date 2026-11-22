import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/check_onboarding_status.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements OnboardingRepository {}

void main() {
  test('returns the repository status', () async {
    final repo = _MockRepo();
    when(() => repo.isOnboardingComplete())
        .thenAnswer((_) async => const Ok(true));
    final result = await CheckOnboardingStatus(repo)(const NoParams());
    expect((result as Ok<bool>).value, isTrue);
    verify(() => repo.isOnboardingComplete()).called(1);
  });
}

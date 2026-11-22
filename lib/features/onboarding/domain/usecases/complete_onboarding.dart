import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';

class CompleteOnboarding implements UseCase<void, LearningPreferences> {
  const CompleteOnboarding(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Result<void>> call(LearningPreferences params) {
    if (!params.course.isAvailable || !params.startLevel.isAvailable) {
      return Future.value(
        const Err(
          ValidationFailure('That option is not available yet. Pick another.'),
        ),
      );
    }
    return _repository.completeOnboarding(params);
  }
}

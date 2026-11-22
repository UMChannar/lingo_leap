import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';

class GetLearningPreferences implements UseCase<LearningPreferences, NoParams> {
  const GetLearningPreferences(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<Result<LearningPreferences>> call(NoParams params) =>
      _repository.getLearningPreferences();
}

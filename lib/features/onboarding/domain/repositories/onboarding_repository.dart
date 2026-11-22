import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';

abstract interface class OnboardingRepository {
  Future<Result<void>> completeOnboarding(LearningPreferences prefs);
  Future<Result<bool>> isOnboardingComplete();
  Future<Result<LearningPreferences>> getLearningPreferences();
}

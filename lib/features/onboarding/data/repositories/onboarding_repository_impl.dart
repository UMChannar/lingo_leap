import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:lingo_leap/features/onboarding/data/models/learning_preferences_model.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._local);

  final OnboardingLocalDataSource _local;

  @override
  Future<Result<void>> completeOnboarding(LearningPreferences prefs) {
    return guard(
      () => _local.saveAndMarkComplete(
        LearningPreferencesModel.fromEntity(prefs),
      ),
    );
  }

  @override
  Future<Result<bool>> isOnboardingComplete() {
    return guard(() async => _local.isOnboardingComplete());
  }

  @override
  Future<Result<LearningPreferences>> getLearningPreferences() {
    return guard(() async {
      final model = await _local.readPreferences();
      if (model == null) {
        throw const CacheException('No learning preferences saved');
      }
      return model.toEntity();
    }, cacheMessage: loadFailureMessage);
  }
}

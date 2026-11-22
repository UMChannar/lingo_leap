import 'package:get_it/get_it.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:lingo_leap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:lingo_leap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/check_onboarding_status.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/get_learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void registerOnboardingFeature(GetIt sl) {
  sl
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSource(
        sl<Database>(),
        sl<PreferencesService>(),
        sl<Uuid>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl<OnboardingLocalDataSource>()),
    )
    ..registerLazySingleton<CompleteOnboarding>(
      () => CompleteOnboarding(sl<OnboardingRepository>()),
    )
    ..registerLazySingleton<CheckOnboardingStatus>(
      () => CheckOnboardingStatus(sl<OnboardingRepository>()),
    )
    ..registerLazySingleton<GetLearningPreferences>(
      () => GetLearningPreferences(sl<OnboardingRepository>()),
    )
    ..registerFactory<OnboardingCubit>(
      () => OnboardingCubit(sl<CompleteOnboarding>()),
    )
    ..registerLazySingleton<OnboardingStatusCubit>(
      () => OnboardingStatusCubit(sl<CheckOnboardingStatus>()),
    );
}

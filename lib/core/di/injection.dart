import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:lingo_leap/core/constants/app_constants.dart';
import 'package:lingo_leap/core/database/app_database.dart';
import 'package:lingo_leap/core/database/db_change_notifier.dart';
import 'package:lingo_leap/core/database/demo_data_seeder.dart';
import 'package:lingo_leap/core/router/app_router.dart';
import 'package:lingo_leap/core/services/audio_player_sound_effects_service.dart';
import 'package:lingo_leap/core/services/device_speech_recognition_service.dart';
import 'package:lingo_leap/core/services/flutter_text_to_speech_service.dart';
import 'package:lingo_leap/core/services/local_notification_service.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/core/services/sound_effects_service.dart';
import 'package:lingo_leap/core/services/speech_recognition_service.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/storage/first_run_cleanup.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/storage/preferences_service_impl.dart';
import 'package:lingo_leap/core/storage/secure_storage_service.dart';
import 'package:lingo_leap/core/storage/secure_storage_service_impl.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/core/utils/system_clock.dart';
import 'package:lingo_leap/features/course/course_injection.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_bot_seeder.dart';
import 'package:lingo_leap/features/leagues/domain/services/league_rules.dart';
import 'package:lingo_leap/features/leagues/leagues_injection.dart';
import 'package:lingo_leap/features/lesson/lesson_injection.dart';
import 'package:lingo_leap/features/onboarding/onboarding_injection.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';
import 'package:lingo_leap/features/practice/practice_injection.dart';
import 'package:lingo_leap/features/profile/profile_injection.dart';
import 'package:lingo_leap/features/progress/domain/services/streak_service.dart';
import 'package:lingo_leap/features/progress/progress_injection.dart';
import 'package:lingo_leap/features/settings/settings_injection.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await PreferencesServiceImpl.create();
  final database = await AppDatabase.open(
    factory: databaseFactory,
    path: join(await getDatabasesPath(), AppConstants.databaseName),
  );

  sl
    ..registerSingleton<PreferencesService>(prefs)
    ..registerSingleton<SecureStorageService>(
      const SecureStorageServiceImpl(FlutterSecureStorage()),
    )
    ..registerSingleton<Database>(database)
    ..registerSingleton<Clock>(const SystemClock())
    ..registerSingleton<Uuid>(const Uuid())
    ..registerSingleton<DbChangeNotifier>(DbChangeNotifier())
    ..registerSingleton<AssetBundle>(rootBundle)
    ..registerLazySingleton<TextToSpeechService>(FlutterTextToSpeechService.new)
    ..registerLazySingleton<SpeechRecognitionService>(
      DeviceSpeechRecognitionService.new,
    )
    ..registerLazySingleton<NotificationService>(LocalNotificationService.new)
    ..registerLazySingleton<SoundEffectsService>(
      () => AudioPlayerSoundEffectsService(sl<PreferencesService>()),
    )
    ..registerLazySingleton<FirstRunCleanup>(
      () =>
          FirstRunCleanup(sl<PreferencesService>(), sl<SecureStorageService>()),
    );

  registerOnboardingFeature(sl);
  registerProgressFeature(sl);
  registerPracticeFeature(sl);
  registerLeaguesFeature(sl);
  registerProfileFeature(sl);
  registerSettingsFeature(sl);
  registerCourseFeature(sl);
  registerLessonFeature(sl);

  sl.registerLazySingleton<DemoDataSeeder>(
    () => DemoDataSeeder(
      sl<Database>(),
      sl<PreferencesService>(),
      sl<DbChangeNotifier>(),
      sl<Clock>(),
      sl<StreakService>(),
      sl<LeagueRules>(),
      sl<LeagueBotSeeder>(),
    ),
  );

  sl.registerLazySingleton<GoRouter>(
    () => createAppRouter(sl<OnboardingStatusCubit>()),
  );
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/app.dart';
import 'package:lingo_leap/core/database/demo_data_seeder.dart';
import 'package:lingo_leap/core/di/injection.dart';
import 'package:lingo_leap/core/services/notification_service.dart';
import 'package:lingo_leap/core/storage/first_run_cleanup.dart';
import 'package:lingo_leap/core/utils/app_bloc_observer.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:lingo_leap/features/course/domain/usecases/seed_course_content.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/course_language.dart';
import 'package:lingo_leap/features/onboarding/presentation/bloc/onboarding_status_cubit.dart';

const List<(String, String)> _fontLicenses = [
  ('Fredoka', 'assets/fonts/OFL-Fredoka.txt'),
  ('Nunito', 'assets/fonts/OFL-Nunito.txt'),
];

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error('Flutter error', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught error', error, stack);
    return true;
  };

  Bloc.observer = AppBlocObserver();

  for (final (name, asset) in _fontLicenses) {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(asset));
    });
  }

  await configureDependencies();
  await sl<FirstRunCleanup>().run();
  await sl<NotificationService>().initialize();
  // Failures are logged inside the repository; the path screen offers a retry.
  for (final course in CourseLanguage.values.where((c) => c.isAvailable)) {
    await sl<SeedCourseContent>()(course.courseId);
  }
  await sl<DemoDataSeeder>().seedIfEmpty();
  await sl<OnboardingStatusCubit>().check();

  runApp(const App());
}

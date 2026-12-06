import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';

class DisableSpeakingTemporarily implements UseCase<void, NoParams> {
  const DisableSpeakingTemporarily(this._preferences, this._clock);

  static const Duration disableDuration = Duration(hours: 1);

  final PreferencesService _preferences;
  final Clock _clock;

  @override
  Future<Result<void>> call(NoParams params) {
    return guard(() async {
      await _preferences.setSpeakDisabledUntil(
        _clock.now().add(disableDuration),
      );
    });
  }
}

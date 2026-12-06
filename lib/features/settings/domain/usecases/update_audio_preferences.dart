import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';

class UpdateAudioPreferences
    implements UseCase<AppSettings, UpdateAudioPreferencesParams> {
  const UpdateAudioPreferences(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<AppSettings>> call(UpdateAudioPreferencesParams params) =>
      _repository.updateAudioPreferences(params);
}

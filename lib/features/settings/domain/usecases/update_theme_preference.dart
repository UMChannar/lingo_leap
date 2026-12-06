import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';

class UpdateThemePreference
    implements UseCase<AppSettings, AppThemePreference> {
  const UpdateThemePreference(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<AppSettings>> call(AppThemePreference preference) =>
      _repository.updateThemePreference(preference);
}

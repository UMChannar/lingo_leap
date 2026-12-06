import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/daily_goal.dart';
import 'package:lingo_leap/features/settings/domain/entities/app_settings.dart';
import 'package:lingo_leap/features/settings/domain/repositories/settings_repository.dart';

class UpdateDailyGoal implements UseCase<AppSettings, DailyGoal> {
  const UpdateDailyGoal(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<AppSettings>> call(DailyGoal goal) =>
      _repository.updateDailyGoal(goal);
}

import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/lesson/domain/entities/lesson_content.dart';
import 'package:lingo_leap/features/lesson/domain/repositories/lesson_repository.dart';
import 'package:lingo_leap/features/lesson/domain/services/supported_exercises.dart';

class LoadLesson implements UseCase<LessonContent, String> {
  const LoadLesson(this._repository, this._preferences, this._clock);

  final LessonRepository _repository;
  final PreferencesService _preferences;
  final Clock _clock;

  @override
  Future<Result<LessonContent>> call(String lessonId) async {
    final result = await _repository.getLessonContent(lessonId);
    final disabledUntil = _preferences.speakDisabledUntil;
    final speakingTemporarilyDisabled =
        disabledUntil != null && _clock.now().isBefore(disabledUntil);
    final speakingAllowed =
        _preferences.speakingExercisesEnabled && !speakingTemporarilyDisabled;
    final listeningAllowed = _preferences.listeningExercisesEnabled;

    return switch (result) {
      Ok(:final value) => Ok(
        value.copyWith(
          exercises: value.exercises.where(isExerciseSupported).where((e) {
            if (!speakingAllowed && e is SpeakExercise) return false;
            if (!listeningAllowed &&
                (e is ListenTapExercise || e is ListenTypeExercise)) {
              return false;
            }
            return true;
          }).toList(),
        ),
      ),
      Err(:final failure) => Err(failure),
    };
  }
}

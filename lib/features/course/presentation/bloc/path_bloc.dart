import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/course/domain/entities/learning_path.dart';
import 'package:lingo_leap/features/course/domain/usecases/seed_course_content.dart';
import 'package:lingo_leap/features/course/domain/usecases/watch_learning_path.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_event.dart';
import 'package:lingo_leap/features/course/presentation/bloc/path_state.dart';
import 'package:lingo_leap/features/onboarding/domain/entities/learning_preferences.dart';
import 'package:lingo_leap/features/onboarding/domain/usecases/get_learning_preferences.dart';

class PathBloc extends Bloc<PathEvent, PathState> {
  PathBloc(this._getPreferences, this._seedContent, this._watchPath)
    : super(const PathState()) {
    on<PathEvent>(_onEvent, transformer: restartable());
  }

  final GetLearningPreferences _getPreferences;
  final SeedCourseContent _seedContent;
  final WatchLearningPath _watchPath;

  Future<void> _onEvent(PathEvent event, Emitter<PathState> emit) async {
    emit(PathState(status: PathStatus.loading, course: state.course));

    final prefs = await _getPreferences(const NoParams());
    final LearningPreferences preferences;
    switch (prefs) {
      case Ok(:final value):
        preferences = value;
      case Err(:final failure):
        emit(PathState(status: PathStatus.failure, failure: failure));
        return;
    }
    final course = preferences.course;
    emit(PathState(status: PathStatus.loading, course: course));

    if (event is PathRetried) {
      final seeded = await _seedContent(course.courseId);
      if (seeded case Err(:final failure)) {
        emit(
          PathState(
            status: PathStatus.failure,
            course: course,
            failure: failure,
          ),
        );
        return;
      }
    }

    await emit.forEach<Result<LearningPath>>(
      _watchPath(course.courseId),
      onData: (result) => switch (result) {
        Ok(:final value) => PathState(
          status: value.isEmpty ? PathStatus.empty : PathStatus.success,
          course: course,
          path: value,
        ),
        Err(:final failure) => PathState(
          status: PathStatus.failure,
          course: course,
          failure: failure,
        ),
      },
    );
  }
}

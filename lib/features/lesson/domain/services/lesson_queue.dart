import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';

class LessonQueue extends Equatable {
  const LessonQueue({
    this.items = const [],
    this.currentIndex = 0,
    this.initialCount = 0,
    this.completedCount = 0,
    this.retriedIds = const {},
  });

  factory LessonQueue.fromExercises(List<Exercise> exercises) {
    return LessonQueue(
      items: List.unmodifiable(exercises),
      initialCount: exercises.length,
    );
  }

  final List<Exercise> items;
  final int currentIndex;
  final int initialCount;
  final int completedCount;
  final Set<String> retriedIds;

  bool get isEmpty => items.isEmpty;

  bool get isComplete => items.isNotEmpty && currentIndex >= items.length;

  Exercise? get current => currentIndex >= 0 && currentIndex < items.length
      ? items[currentIndex]
      : null;

  bool get isCurrentRetry =>
      current != null && retriedIds.contains(current!.id);

  double get progress {
    if (initialCount <= 0) return 0;
    return (completedCount / initialCount).clamp(0.0, 1.0);
  }

  LessonQueue markCorrect() {
    if (current == null) return this;
    return LessonQueue(
      items: items,
      currentIndex: currentIndex + 1,
      initialCount: initialCount,
      completedCount: completedCount + 1,
      retriedIds: retriedIds,
    );
  }

  LessonQueue markWrong() {
    final exercise = current;
    if (exercise == null) return this;
    return LessonQueue(
      items: List.unmodifiable([...items, exercise]),
      currentIndex: currentIndex + 1,
      initialCount: initialCount,
      completedCount: completedCount,
      retriedIds: Set.unmodifiable({...retriedIds, exercise.id}),
    );
  }

  LessonQueue skipSpeakingExercises() {
    if (currentIndex >= items.length) return this;
    final past = items.sublist(0, currentIndex);
    final remaining = items.sublist(currentIndex);
    final kept = <Exercise>[];
    final skippedIds = <String>{};
    for (final exercise in remaining) {
      if (exercise is SpeakExercise) {
        skippedIds.add(exercise.id);
      } else {
        kept.add(exercise);
      }
    }
    if (skippedIds.isEmpty) return this;
    final nextInitialCount = (initialCount - skippedIds.length).clamp(
      0,
      initialCount,
    );
    return LessonQueue(
      items: List.unmodifiable([...past, ...kept]),
      currentIndex: currentIndex,
      initialCount: nextInitialCount,
      completedCount: completedCount,
      retriedIds: retriedIds,
    );
  }

  @override
  List<Object?> get props => [
    items,
    currentIndex,
    initialCount,
    completedCount,
    retriedIds,
  ];
}

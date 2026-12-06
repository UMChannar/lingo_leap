import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/features/lesson/domain/services/lesson_queue.dart';

import '../../lesson_fixtures.dart';

void main() {
  test('empty queue reports empty and zero progress', () {
    final queue = LessonQueue.fromExercises(const []);
    expect(queue.isEmpty, isTrue);
    expect(queue.isComplete, isFalse);
    expect(queue.current, isNull);
    expect(queue.progress, 0);
  });

  test('answering every exercise correctly advances progress to 1.0', () {
    var queue = LessonQueue.fromExercises([
      mcqExercise,
      wordBankExercise,
      matchPairsExercise,
    ]);

    expect(queue.current, mcqExercise);
    expect(queue.progress, 0);
    expect(queue.isCurrentRetry, isFalse);

    queue = queue.markCorrect();
    expect(queue.current, wordBankExercise);
    expect(queue.progress, closeTo(1 / 3, 0.001));

    queue = queue.markCorrect();
    expect(queue.current, matchPairsExercise);
    expect(queue.progress, closeTo(2 / 3, 0.001));

    queue = queue.markCorrect();
    expect(queue.current, isNull);
    expect(queue.isComplete, isTrue);
    expect(queue.progress, 1.0);
  });

  test(
    'wrong answer re-queues exercise at the end without advancing progress',
    () {
      var queue = LessonQueue.fromExercises([mcqExercise, wordBankExercise]);

      queue = queue.markWrong();
      expect(queue.current, wordBankExercise);
      expect(queue.progress, 0);
      expect(queue.isCurrentRetry, isFalse);

      queue = queue.markCorrect();
      expect(queue.current, mcqExercise);
      expect(queue.progress, 0.5);
      expect(queue.isCurrentRetry, isTrue);

      queue = queue.markCorrect();
      expect(queue.isComplete, isTrue);
      expect(queue.progress, 1.0);
    },
  );

  test('getting the last remaining exercise wrong immediately retries it', () {
    var queue = LessonQueue.fromExercises([mcqExercise]);

    queue = queue.markWrong();
    expect(queue.isComplete, isFalse);
    expect(queue.current, mcqExercise);
    expect(queue.isCurrentRetry, isTrue);
    expect(queue.progress, 0);

    queue = queue.markCorrect();
    expect(queue.isComplete, isTrue);
    expect(queue.progress, 1.0);
  });

  test('calling markCorrect or markWrong after completion is a no-op', () {
    final done = LessonQueue.fromExercises([mcqExercise]).markCorrect();
    expect(done.markCorrect(), done);
    expect(done.markWrong(), done);
  });

  test('skipSpeakingExercises removes current and remaining speak items', () {
    var queue = LessonQueue.fromExercises([
      mcqExercise,
      speakExercise,
      fillBlankExercise,
      speakExercise,
    ]);

    queue = queue.markCorrect();
    expect(queue.current, speakExercise);

    queue = queue.skipSpeakingExercises();
    expect(queue.current, fillBlankExercise);
    expect(queue.initialCount, 3);
    expect(queue.isComplete, isFalse);

    queue = queue.markCorrect();
    expect(queue.isComplete, isTrue);
  });

  test(
    'skipSpeakingExercises completes queue when only speak items remain',
    () {
      var queue = LessonQueue.fromExercises([mcqExercise, speakExercise]);
      queue = queue.markCorrect();
      expect(queue.current, speakExercise);

      queue = queue.skipSpeakingExercises();
      expect(queue.isComplete, isTrue);
      expect(queue.progress, 1.0);
    },
  );
}

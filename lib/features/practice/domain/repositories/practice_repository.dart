import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';

abstract interface class PracticeRepository {
  Stream<Result<PracticeOverview>> watchOverview();

  Stream<Result<List<LearnedWord>>> watchVocabulary();

  Future<Result<List<LearnedWord>>> getPracticeWords({int limit = 10});

  Future<Result<List<Exercise>>> getMistakeExercises({int limit = 10});

  Future<Result<void>> recordLearnedWords(RecordLearnedWordsParams params);

  Future<Result<LearnedWord>> reviewWord(ReviewWordParams params);

  Future<Result<void>> recordMistake(RecordMistakeParams params);

  Future<Result<void>> clearMistake(String exerciseId);
}

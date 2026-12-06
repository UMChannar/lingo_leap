import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/domain/entities/exercise.dart';
import 'package:lingo_leap/features/practice/data/datasources/practice_local_data_source.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_overview.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/repositories/practice_repository.dart';

class PracticeRepositoryImpl implements PracticeRepository {
  const PracticeRepositoryImpl(this._localDataSource);

  final PracticeLocalDataSource _localDataSource;

  @override
  Stream<Result<PracticeOverview>> watchOverview() =>
      guardStream(_localDataSource.watchOverview);

  @override
  Stream<Result<List<LearnedWord>>> watchVocabulary() =>
      guardStream(_localDataSource.watchVocabulary);

  @override
  Future<Result<List<LearnedWord>>> getPracticeWords({int limit = 10}) => guard(
    () => _localDataSource.getPracticeWords(limit: limit),
    cacheMessage: loadFailureMessage,
  );

  @override
  Future<Result<List<Exercise>>> getMistakeExercises({int limit = 10}) => guard(
    () => _localDataSource.getMistakeExercises(limit: limit),
    cacheMessage: loadFailureMessage,
  );

  @override
  Future<Result<void>> recordLearnedWords(RecordLearnedWordsParams params) =>
      guard(() => _localDataSource.recordLearnedWords(params));

  @override
  Future<Result<LearnedWord>> reviewWord(ReviewWordParams params) =>
      guard(() => _localDataSource.reviewWord(params));

  @override
  Future<Result<void>> recordMistake(RecordMistakeParams params) =>
      guard(() => _localDataSource.recordMistake(params));

  @override
  Future<Result<void>> clearMistake(String exerciseId) =>
      guard(() => _localDataSource.clearMistake(exerciseId));
}

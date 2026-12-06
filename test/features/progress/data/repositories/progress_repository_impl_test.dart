import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:lingo_leap/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:lingo_leap/features/progress/domain/entities/user_progress.dart';
import 'package:mocktail/mocktail.dart';

class _MockProgressLocalDataSource extends Mock
    implements ProgressLocalDataSource {}

void main() {
  late ProgressLocalDataSource dataSource;
  late ProgressRepositoryImpl repository;

  const baseProgress = UserProgress(
    totalXp: 40,
    dailyGoalXp: 20,
    todayXp: 20,
    gems: 20,
    hearts: 3,
    heartsLastRegenAt: null,
    streakCurrent: 2,
    streakLongest: 2,
    streakLastActiveDate: '2026-03-10',
    streakFreezes: 0,
  );

  setUp(() {
    dataSource = _MockProgressLocalDataSource();
    repository = ProgressRepositoryImpl(dataSource);
  });

  test(
    'refillHeartsWithGems returns ValidationFailure when gems < 50',
    () async {
      when(() => dataSource.getProgress())
          .thenAnswer((_) async => baseProgress);

      final result = await repository.refillHeartsWithGems();

      expect(
        result,
        isA<Err<UserProgress>>().having(
          (e) => e.failure,
          'failure',
          isA<ValidationFailure>(),
        ),
      );
    },
  );

  test(
    'buyStreakFreezeWithGems returns ValidationFailure when gems < 30',
    () async {
      when(() => dataSource.getProgress())
          .thenAnswer((_) async => baseProgress);

      final result = await repository.buyStreakFreezeWithGems();

      expect(
        result,
        isA<Err<UserProgress>>().having(
          (e) => e.failure,
          'failure',
          isA<ValidationFailure>(),
        ),
      );
    },
  );

  test('maps CacheException on getProgress to CacheFailure', () async {
    when(() => dataSource.getProgress()).thenThrow(const CacheException('db'));

    final result = await repository.getProgress();

    expect(
      result,
      isA<Err<UserProgress>>().having(
        (e) => e.failure,
        'failure',
        isA<CacheFailure>(),
      ),
    );
  });
}

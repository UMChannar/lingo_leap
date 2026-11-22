import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';

void main() {
  test('success returns Ok', () async {
    final result = await guard(() async => 42);
    expect(result, isA<Ok<int>>());
    expect((result as Ok<int>).value, 42);
  });

  test('CacheException maps to CacheFailure with a friendly message', () async {
    final result = await guard<int>(
      () async => throw const CacheException('db exploded'),
    );
    final failure = (result as Err<int>).failure;
    expect(failure, isA<CacheFailure>());
    expect(failure.message, cacheFailureMessage);
    expect(failure.message, isNot(contains('db exploded')));
  });

  test('unknown errors map to CacheFailure with the generic message', () async {
    final result = await guard<int>(() async => throw StateError('secret'));
    final failure = (result as Err<int>).failure;
    expect(failure, isA<CacheFailure>());
    expect(failure.message, genericFailureMessage);
    expect(failure.message, isNot(contains('secret')));
  });
}

import 'dart:async';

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

  test('cacheMessage overrides the CacheException message', () async {
    final result = await guard<int>(
      () async => throw const CacheException('x'),
      cacheMessage: loadFailureMessage,
    );
    expect((result as Err<int>).failure.message, loadFailureMessage);
  });

  test('cacheMessage does not change the generic message', () async {
    final result = await guard<int>(
      () async => throw StateError('x'),
      cacheMessage: loadFailureMessage,
    );
    expect((result as Err<int>).failure.message, genericFailureMessage);
  });

  group('guardStream', () {
    test('wraps data in Ok', () async {
      final results = await guardStream(() => Stream.fromIterable([1, 2]))
          .toList();
      expect(results.map((r) => (r as Ok<int>).value), [1, 2]);
    });

    test('turns errors into Err and keeps listening', () async {
      final controller = StreamController<int>();
      final results = <Result<int>>[];
      final sub = guardStream(() => controller.stream).listen(results.add);
      final done = sub.asFuture<void>();
      controller
        ..add(1)
        ..addError(const CacheException('db exploded'))
        ..add(2);
      await controller.close();
      await done;

      expect(results, hasLength(3));
      expect((results[0] as Ok<int>).value, 1);
      final failure = (results[1] as Err<int>).failure;
      expect(failure, isA<CacheFailure>());
      expect(failure.message, loadFailureMessage);
      expect(failure.message, isNot(contains('db exploded')));
      expect((results[2] as Ok<int>).value, 2);
    });

    test('unexpected errors use the generic message', () async {
      final results = await guardStream<int>(
        () => Stream<int>.error(StateError('secret')),
      ).toList();
      expect(
        (results.single as Err<int>).failure.message,
        genericFailureMessage,
      );
    });

    test('a synchronous throw becomes a single Err', () async {
      final results = await guardStream<int>(
        () => throw const CacheException('x'),
      ).toList();
      expect((results.single as Err<int>).failure.message, loadFailureMessage);
    });
  });
}

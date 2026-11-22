import 'dart:async';

import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';

const String cacheFailureMessage =
    'We could not save your data on this device. Please try again.';
const String loadFailureMessage =
    'We could not load your data on this device. Please try again.';
const String genericFailureMessage = 'Something went wrong. Please try again.';

Failure _failureFor(Object error, StackTrace stack, String cacheMessage) {
  if (error is CacheException) {
    AppLogger.error('Cache error', error, stack);
    return CacheFailure(cacheMessage);
  }
  AppLogger.error('Unexpected error', error, stack);
  return const CacheFailure(genericFailureMessage);
}

Future<Result<T>> guard<T>(
  Future<T> Function() body, {
  String cacheMessage = cacheFailureMessage,
}) async {
  try {
    return Ok(await body());
  } catch (e, st) {
    return Err(_failureFor(e, st, cacheMessage));
  }
}

Stream<Result<T>> guardStream<T>(
  Stream<T> Function() body, {
  String cacheMessage = loadFailureMessage,
}) {
  final Stream<T> source;
  try {
    source = body();
  } catch (e, st) {
    return Stream.value(Err(_failureFor(e, st, cacheMessage)));
  }
  return source.transform(
    StreamTransformer<T, Result<T>>.fromHandlers(
      handleData: (data, sink) => sink.add(Ok(data)),
      handleError: (error, stack, sink) =>
          sink.add(Err(_failureFor(error, stack, cacheMessage))),
    ),
  );
}

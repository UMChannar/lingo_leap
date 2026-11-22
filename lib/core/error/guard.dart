import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';

const String cacheFailureMessage =
    'We could not save your data on this device. Please try again.';
const String genericFailureMessage = 'Something went wrong. Please try again.';

Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on CacheException catch (e, st) {
    AppLogger.error('Cache error', e, st);
    return const Err(CacheFailure(cacheFailureMessage));
  } catch (e, st) {
    AppLogger.error('Unexpected error', e, st);
    return const Err(CacheFailure(genericFailureMessage));
  }
}

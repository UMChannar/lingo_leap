import 'package:logger/logger.dart';

abstract final class AppLogger {
  static final Logger _logger = Logger(printer: SimplePrinter());

  static void debug(String message) {
    assert(() {
      _logger.d(message);
      return true;
    }());
  }

  static void info(String message) {
    assert(() {
      _logger.i(message);
      return true;
    }());
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}

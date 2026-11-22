import 'package:lingo_leap/core/error/exceptions.dart';

/// Typed readers for bundled course JSON. Every problem becomes a
/// [CacheException] that names the offending field, never the content.
abstract final class JsonFields {
  static Never _fail(String key, String expected) =>
      throw CacheException('Invalid course content: "$key" must be $expected');

  static String string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is String && value.isNotEmpty) return value;
    _fail(key, 'a non-empty string');
  }

  static int integer(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is int) return value;
    _fail(key, 'an integer');
  }

  static Map<String, Object?> object(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is Map<String, Object?>) return value;
    _fail(key, 'an object');
  }

  static List<Map<String, Object?>> objects(
    Map<String, Object?> map,
    String key,
  ) {
    final value = map[key];
    if (value is List<Object?> &&
        value.every((e) => e is Map<String, Object?>)) {
      return value.cast<Map<String, Object?>>();
    }
    _fail(key, 'a list of objects');
  }

  static List<String> strings(
    Map<String, Object?> map,
    String key, {
    bool optional = false,
  }) {
    final value = map[key];
    if (value == null && optional) return const [];
    if (value is List<Object?> && value.every((e) => e is String)) {
      return value.cast<String>();
    }
    _fail(key, 'a list of strings');
  }

  static T enumValue<T extends Enum>(
    List<T> values,
    Map<String, Object?> map,
    String key,
  ) {
    final raw = string(map, key);
    for (final value in values) {
      if (value.name == raw) return value;
    }
    _fail(key, 'a known value');
  }
}

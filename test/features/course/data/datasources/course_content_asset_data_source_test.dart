import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/features/course/data/datasources/course_content_asset_data_source.dart';
import 'package:mocktail/mocktail.dart';

class _MockBundle extends Mock implements AssetBundle {}

void main() {
  late _MockBundle bundle;
  late CourseContentAssetDataSource source;

  setUp(() {
    bundle = _MockBundle();
    source = CourseContentAssetDataSource(bundle);
  });

  test('loads and decodes the course asset', () async {
    when(() => bundle.loadString('assets/content/es_en/course.json'))
        .thenAnswer((_) async => '{"id":"es_en","contentVersion":3}');
    final raw = await source.loadRaw('es_en');
    expect(raw['id'], 'es_en');
    expect(source.readVersion(raw), 3);
  });

  test('invalid JSON throws CacheException', () async {
    when(() => bundle.loadString(any())).thenAnswer((_) async => '{nope');
    await expectLater(source.loadRaw('es_en'), throwsA(isA<CacheException>()));
  });

  test('a JSON array instead of an object throws CacheException', () async {
    when(() => bundle.loadString(any())).thenAnswer((_) async => '[1,2]');
    await expectLater(source.loadRaw('es_en'), throwsA(isA<CacheException>()));
  });

  test('a missing asset throws CacheException', () async {
    when(() => bundle.loadString(any())).thenThrow(Exception('not found'));
    await expectLater(source.loadRaw('xx_en'), throwsA(isA<CacheException>()));
  });

  test('readVersion rejects a missing version', () {
    expect(
      () => source.readVersion(const {'id': 'es_en'}),
      throwsA(isA<CacheException>()),
    );
  });
}

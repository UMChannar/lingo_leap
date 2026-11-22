import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/exceptions.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/guard.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/course/data/datasources/course_content_asset_data_source.dart';
import 'package:lingo_leap/features/course/data/datasources/course_local_data_source.dart';
import 'package:lingo_leap/features/course/data/models/course_content_model.dart';
import 'package:lingo_leap/features/course/data/repositories/course_repository_impl.dart';
import 'package:lingo_leap/features/course/domain/entities/course_outline.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';
import 'package:mocktail/mocktail.dart';

import '../../course_fixtures.dart';
import '../models/course_content_model_test.dart' show validCourse;

class _MockAssets extends Mock implements CourseContentAssetDataSource {}

class _MockLocal extends Mock implements CourseLocalDataSource {}

void main() {
  late _MockAssets assets;
  late _MockLocal local;
  late CourseRepositoryImpl repo;
  late CourseContentModel model;
  final raw = validCourse();

  setUpAll(() {
    model = CourseContentModel.fromJson(raw, expectedCourseId: 'es_en');
    registerFallbackValue(model);
  });

  setUp(() {
    assets = _MockAssets();
    local = _MockLocal();
    repo = CourseRepositoryImpl(assets, local);
    when(() => assets.loadRaw('es_en')).thenAnswer((_) async => raw);
    when(() => assets.readVersion(raw)).thenReturn(2);
    when(() => assets.parse(raw, 'es_en')).thenReturn(model);
    when(() => local.replaceContent(any())).thenAnswer((_) async {});
  });

  group('seedCourseContent', () {
    test('imports when nothing is stored', () async {
      when(() => local.storedContentVersion('es_en'))
          .thenAnswer((_) async => null);
      final result = await repo.seedCourseContent('es_en');
      expect((result as Ok<bool>).value, isTrue);
      verify(() => local.replaceContent(model)).called(1);
    });

    test('imports when the bundled version is newer', () async {
      when(() => local.storedContentVersion('es_en'))
          .thenAnswer((_) async => 1);
      final result = await repo.seedCourseContent('es_en');
      expect((result as Ok<bool>).value, isTrue);
      verify(() => local.replaceContent(model)).called(1);
    });

    test('skips when the stored version is equal', () async {
      when(() => local.storedContentVersion('es_en'))
          .thenAnswer((_) async => 2);
      final result = await repo.seedCourseContent('es_en');
      expect((result as Ok<bool>).value, isFalse);
      verifyNever(() => local.replaceContent(any()));
      verifyNever(() => assets.parse(any(), any()));
    });

    test('skips when the stored version is higher', () async {
      when(() => local.storedContentVersion('es_en'))
          .thenAnswer((_) async => 9);
      final result = await repo.seedCourseContent('es_en');
      expect((result as Ok<bool>).value, isFalse);
      verifyNever(() => local.replaceContent(any()));
    });

    test('a parse error never replaces content', () async {
      when(() => local.storedContentVersion('es_en'))
          .thenAnswer((_) async => 1);
      when(() => assets.parse(raw, 'es_en'))
          .thenThrow(const CacheException('bad'));
      final result = await repo.seedCourseContent('es_en');
      final failure = (result as Err<bool>).failure;
      expect(failure, isA<CacheFailure>());
      expect(failure.message, loadFailureMessage);
      verifyNever(() => local.replaceContent(any()));
    });

    test('a load error becomes Err', () async {
      when(() => assets.loadRaw('es_en'))
          .thenThrow(const CacheException('missing'));
      final result = await repo.seedCourseContent('es_en');
      expect(result, isA<Err<bool>>());
    });
  });

  group('watchCourseOutline', () {
    test('wraps outlines in Ok', () async {
      final outline = buildOutline();
      when(() => local.watchOutline('es_en'))
          .thenAnswer((_) => Stream.value(outline));
      final results = await repo.watchCourseOutline('es_en').toList();
      expect((results.single as Ok<CourseOutline>).value, outline);
    });

    test('stream errors become Err', () async {
      when(() => local.watchOutline('es_en')).thenAnswer(
        (_) => Stream<CourseOutline>.error(const CacheException('db')),
      );
      final results = await repo.watchCourseOutline('es_en').toList();
      final failure = (results.single as Err<CourseOutline>).failure;
      expect(failure.message, loadFailureMessage);
    });
  });

  group('getUnitGuidebook', () {
    test('returns the guidebook entity', () async {
      when(() => local.getUnit('es_en.u1'))
          .thenAnswer((_) async => model.units.first);
      final result = await repo.getUnitGuidebook('es_en.u1');
      final guidebook = (result as Ok<UnitGuidebook>).value;
      expect(guidebook.unitTitle, 'Greetings');
      expect(guidebook.unitNumber, 1);
    });

    test('an unknown unit becomes Err', () async {
      when(() => local.getUnit('x')).thenThrow(const CacheException('nf'));
      final result = await repo.getUnitGuidebook('x');
      expect(result, isA<Err<UnitGuidebook>>());
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/core/utils/clock.dart';
import 'package:lingo_leap/features/lesson/domain/usecases/disable_speaking_temporarily.dart';
import 'package:mocktail/mocktail.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  late PreferencesService preferences;
  late DisableSpeakingTemporarily useCase;
  final now = DateTime.utc(2026, 3, 1, 12);

  setUp(() {
    preferences = _MockPreferencesService();
    useCase = DisableSpeakingTemporarily(preferences, _FixedClock(now));
  });

  test('stores speakDisabledUntil 1 hour from now', () async {
    when(() => preferences.setSpeakDisabledUntil(any()))
        .thenAnswer((_) async {});

    final result = await useCase(const NoParams());

    expect(result, isA<Ok<void>>());
    verify(
      () =>
          preferences.setSpeakDisabledUntil(now.add(const Duration(hours: 1))),
    ).called(1);
  });

  test('maps unexpected errors to Err', () async {
    when(() => preferences.setSpeakDisabledUntil(any()))
        .thenThrow(Exception('disk full'));

    final result = await useCase(const NoParams());

    expect(result, isA<Err<void>>());
  });
}

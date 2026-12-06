import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingo_leap/core/services/audio_player_sound_effects_service.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

class _MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late PreferencesService prefs;
  late AudioPlayer player;
  late AudioPlayerSoundEffectsService service;

  setUpAll(() {
    registerFallbackValue(AssetSource('audio/correct.wav'));
  });

  setUp(() {
    prefs = _MockPreferencesService();
    player = _MockAudioPlayer();
    service = AudioPlayerSoundEffectsService(prefs, player);
    when(() => player.stop()).thenAnswer((_) async {});
    when(() => player.play(any())).thenAnswer((_) async {});
  });

  test('plays correct, wrong and complete chimes when enabled', () async {
    when(() => prefs.soundEffectsEnabled).thenReturn(true);

    await service.playCorrect();
    await service.playWrong();
    await service.playComplete();

    verify(() => player.play(any())).called(3);
  });

  test('skips playback when soundEffectsEnabled is false', () async {
    when(() => prefs.soundEffectsEnabled).thenReturn(false);

    await service.playCorrect();
    await service.playWrong();
    await service.playComplete();

    verifyNever(() => player.play(any()));
  });
}

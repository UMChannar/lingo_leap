import 'package:audioplayers/audioplayers.dart';
import 'package:lingo_leap/core/services/sound_effects_service.dart';
import 'package:lingo_leap/core/storage/preferences_service.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';

class AudioPlayerSoundEffectsService implements SoundEffectsService {
  AudioPlayerSoundEffectsService(this._preferences, [AudioPlayer? player])
    : _player = player;

  final PreferencesService _preferences;
  AudioPlayer? _player;

  static const String _correctAsset = 'audio/correct.wav';
  static const String _wrongAsset = 'audio/wrong.wav';
  static const String _completeAsset = 'audio/complete.wav';

  @override
  Future<void> playCorrect() => _play(_correctAsset);

  @override
  Future<void> playWrong() => _play(_wrongAsset);

  @override
  Future<void> playComplete() => _play(_completeAsset);

  Future<void> _play(String assetPath) async {
    if (!_preferences.soundEffectsEnabled) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (error, stackTrace) {
      AppLogger.warning('Sound effect playback failed', error, stackTrace);
    }
  }
}

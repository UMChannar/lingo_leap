import 'package:flutter_tts/flutter_tts.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';

class FlutterTextToSpeechService implements TextToSpeechService {
  FlutterTextToSpeechService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  static const double _normalRate = 0.48;
  static const double _slowRate = 0.28;

  @override
  Future<void> speak(
    String text, {
    String languageCode = 'es-ES',
    bool slow = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    try {
      await _tts.stop();
      await _tts.setLanguage(languageCode);
      await _tts.setSpeechRate(slow ? _slowRate : _normalRate);
      await _tts.speak(trimmed);
    } catch (error, stackTrace) {
      AppLogger.warning('TTS speak failed', error, stackTrace);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (error, stackTrace) {
      AppLogger.warning('TTS stop failed', error, stackTrace);
    }
  }
}

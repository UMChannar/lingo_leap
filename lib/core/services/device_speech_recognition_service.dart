import 'package:lingo_leap/core/services/speech_recognition_service.dart';
import 'package:lingo_leap/core/utils/app_logger.dart';
import 'package:speech_to_text/speech_to_text.dart';

class DeviceSpeechRecognitionService implements SpeechRecognitionService {
  DeviceSpeechRecognitionService([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;
  SpeechErrorCallback? _onError;
  void Function()? _onDone;

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<bool> startListening({
    required SpeechResultCallback onResult,
    required SpeechErrorCallback onError,
    required void Function() onDone,
    String localeId = 'es_ES',
  }) async {
    _onError = onError;
    _onDone = onDone;

    try {
      if (!_initialized) {
        _initialized = await _speech.initialize(
          onError: (error) {
            AppLogger.warning('STT error: ${error.errorMsg}');
            _onError?.call(error.errorMsg);
          },
          onStatus: (status) {
            if (status == SpeechToText.doneStatus ||
                status == SpeechToText.notListeningStatus) {
              _onDone?.call();
            }
          },
        );
      }

      if (!_initialized) return false;

      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 12),
          pauseFor: const Duration(seconds: 3),
        ),
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
      return true;
    } catch (error, stackTrace) {
      AppLogger.warning('STT startListening failed', error, stackTrace);
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (error, stackTrace) {
      AppLogger.warning('STT stopListening failed', error, stackTrace);
    }
  }
}

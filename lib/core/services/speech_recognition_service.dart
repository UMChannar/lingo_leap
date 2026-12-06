typedef SpeechResultCallback = void Function(String transcript, bool isFinal);
typedef SpeechErrorCallback = void Function(String message);

abstract interface class SpeechRecognitionService {
  bool get isListening;

  Future<bool> startListening({
    required SpeechResultCallback onResult,
    required SpeechErrorCallback onError,
    required void Function() onDone,
    String localeId = 'es_ES',
  });

  Future<void> stopListening();
}

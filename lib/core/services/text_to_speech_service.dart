abstract interface class TextToSpeechService {
  Future<void> speak(
    String text, {
    String languageCode = 'es-ES',
    bool slow = false,
  });

  Future<void> stop();
}

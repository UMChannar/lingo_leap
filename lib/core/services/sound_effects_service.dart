abstract interface class SoundEffectsService {
  Future<void> playCorrect();

  Future<void> playWrong();

  Future<void> playComplete();
}

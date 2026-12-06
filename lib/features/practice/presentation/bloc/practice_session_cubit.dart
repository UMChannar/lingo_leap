import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/entities/practice_params.dart';
import 'package:lingo_leap/features/practice/domain/usecases/get_practice_words.dart';
import 'package:lingo_leap/features/practice/domain/usecases/review_word.dart';
import 'package:lingo_leap/features/progress/domain/usecases/earn_practice_heart.dart';

enum PracticeSessionStatus { loading, empty, active, completed, failure }

final class PracticeSessionState extends Equatable {
  const PracticeSessionState({
    this.status = PracticeSessionStatus.loading,
    this.words = const [],
    this.currentIndex = 0,
    this.revealed = false,
    this.failure,
  });

  final PracticeSessionStatus status;
  final List<LearnedWord> words;
  final int currentIndex;
  final bool revealed;
  final Failure? failure;

  LearnedWord? get currentWord =>
      currentIndex >= 0 && currentIndex < words.length
      ? words[currentIndex]
      : null;

  double get progress =>
      words.isEmpty ? 0 : (currentIndex / words.length).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [status, words, currentIndex, revealed, failure];
}

class PracticeSessionCubit extends Cubit<PracticeSessionState> {
  PracticeSessionCubit(
    this._getPracticeWords,
    this._reviewWord,
    this._earnPracticeHeart,
    this._ttsService,
  ) : super(const PracticeSessionState());

  final GetPracticeWords _getPracticeWords;
  final ReviewWord _reviewWord;
  final EarnPracticeHeart _earnPracticeHeart;
  final TextToSpeechService _ttsService;

  Future<void> start({int limit = 10}) async {
    emit(const PracticeSessionState(status: PracticeSessionStatus.loading));
    final result = await _getPracticeWords(limit);
    if (isClosed) return;
    switch (result) {
      case Err(:final failure):
        emit(
          PracticeSessionState(
            status: PracticeSessionStatus.failure,
            failure: failure,
          ),
        );
      case Ok(:final value):
        if (value.isEmpty) {
          emit(const PracticeSessionState(status: PracticeSessionStatus.empty));
          return;
        }
        emit(
          PracticeSessionState(
            status: PracticeSessionStatus.active,
            words: value,
          ),
        );
    }
  }

  void reveal() {
    if (state.status != PracticeSessionStatus.active || state.revealed) return;
    emit(
      PracticeSessionState(
        status: state.status,
        words: state.words,
        currentIndex: state.currentIndex,
        revealed: true,
      ),
    );
  }

  Future<void> speakCurrent() async {
    final word = state.currentWord;
    if (word == null) return;
    await _ttsService.speak(word.target);
  }

  Future<void> rateCurrent({required int quality}) async {
    final word = state.currentWord;
    if (state.status != PracticeSessionStatus.active || word == null) return;

    await _reviewWord(ReviewWordParams(wordId: word.id, quality: quality));
    if (isClosed) return;

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.words.length) {
      await _earnPracticeHeart(const NoParams());
      if (isClosed) return;
      emit(
        PracticeSessionState(
          status: PracticeSessionStatus.completed,
          words: state.words,
          currentIndex: nextIndex,
        ),
      );
      return;
    }

    emit(
      PracticeSessionState(
        status: PracticeSessionStatus.active,
        words: state.words,
        currentIndex: nextIndex,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _ttsService.stop();
    return super.close();
  }
}

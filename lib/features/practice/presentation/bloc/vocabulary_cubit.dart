import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/core/services/text_to_speech_service.dart';
import 'package:lingo_leap/core/usecase/usecase.dart';
import 'package:lingo_leap/features/practice/domain/entities/learned_word.dart';
import 'package:lingo_leap/features/practice/domain/usecases/watch_vocabulary.dart';

enum VocabularyStatus { initial, loading, success, empty, failure }

final class VocabularyState extends Equatable {
  const VocabularyState({
    this.status = VocabularyStatus.initial,
    this.words = const [],
    this.query = '',
    this.failure,
  });

  final VocabularyStatus status;
  final List<LearnedWord> words;
  final String query;
  final Failure? failure;

  List<LearnedWord> get filteredWords {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return words;
    return words
        .where(
          (w) =>
              w.target.toLowerCase().contains(trimmed) ||
              w.native.toLowerCase().contains(trimmed),
        )
        .toList();
  }

  @override
  List<Object?> get props => [status, words, query, failure];
}

class VocabularyCubit extends Cubit<VocabularyState> {
  VocabularyCubit(this._watchVocabulary, this._ttsService)
    : super(const VocabularyState());

  final WatchVocabulary _watchVocabulary;
  final TextToSpeechService _ttsService;
  StreamSubscription<Result<List<LearnedWord>>>? _subscription;

  void start() {
    emit(const VocabularyState(status: VocabularyStatus.loading));
    _subscription?.cancel();
    _subscription = _watchVocabulary(const NoParams()).listen((result) {
      if (isClosed) return;
      emit(switch (result) {
        Ok(:final value) => VocabularyState(
          status: value.isEmpty
              ? VocabularyStatus.empty
              : VocabularyStatus.success,
          words: value,
          query: state.query,
        ),
        Err(:final failure) => VocabularyState(
          status: VocabularyStatus.failure,
          failure: failure,
        ),
      });
    });
  }

  void updateQuery(String query) {
    emit(
      VocabularyState(
        status: state.status,
        words: state.words,
        query: query,
        failure: state.failure,
      ),
    );
  }

  Future<void> speak(String target) => _ttsService.speak(target);

  @override
  Future<void> close() async {
    await _ttsService.stop();
    await _subscription?.cancel();
    return super.close();
  }
}

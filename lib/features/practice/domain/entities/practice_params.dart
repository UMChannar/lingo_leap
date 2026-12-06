import 'package:equatable/equatable.dart';

class PracticeWordInput extends Equatable {
  const PracticeWordInput({required this.target, required this.native});

  final String target;
  final String native;

  @override
  List<Object?> get props => [target, native];
}

class RecordLearnedWordsParams extends Equatable {
  const RecordLearnedWordsParams({required this.courseId, required this.words});

  final String courseId;
  final List<PracticeWordInput> words;

  @override
  List<Object?> get props => [courseId, words];
}

class ReviewWordParams extends Equatable {
  const ReviewWordParams({required this.wordId, required this.quality});

  final String wordId;
  final int quality;

  @override
  List<Object?> get props => [wordId, quality];
}

class RecordMistakeParams extends Equatable {
  const RecordMistakeParams({
    required this.exerciseId,
    required this.lessonId,
    required this.courseId,
  });

  final String exerciseId;
  final String lessonId;
  final String courseId;

  @override
  List<Object?> get props => [exerciseId, lessonId, courseId];
}

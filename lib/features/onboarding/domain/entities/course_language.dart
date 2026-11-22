enum CourseLanguage {
  spanish('es_en', isAvailable: true),
  french('fr_en', isAvailable: false),
  german('de_en', isAvailable: false),
  italian('it_en', isAvailable: false),
  japanese('ja_en', isAvailable: false);

  const CourseLanguage(this.courseId, {required this.isAvailable});

  final String courseId;
  final bool isAvailable;

  /// Course ids are `<target>_<source>`: `es_en` teaches Spanish to English
  /// speakers.
  String get targetLanguageCode => courseId.split('_').first.toUpperCase();
}

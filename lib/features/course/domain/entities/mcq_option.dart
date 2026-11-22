import 'package:equatable/equatable.dart';
import 'package:lingo_leap/features/course/domain/entities/picture_key.dart';

class McqOption extends Equatable {
  const McqOption({required this.text, required this.picture});

  final String text;
  final PictureKey picture;

  @override
  List<Object?> get props => [text, picture];
}

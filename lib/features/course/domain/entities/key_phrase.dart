import 'package:equatable/equatable.dart';

class KeyPhrase extends Equatable {
  const KeyPhrase({required this.target, required this.native});

  final String target;
  final String native;

  @override
  List<Object?> get props => [target, native];
}

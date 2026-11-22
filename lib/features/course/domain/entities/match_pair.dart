import 'package:equatable/equatable.dart';

class MatchPair extends Equatable {
  const MatchPair({required this.target, required this.native});

  final String target;
  final String native;

  @override
  List<Object?> get props => [target, native];
}

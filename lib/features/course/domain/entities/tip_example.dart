import 'package:equatable/equatable.dart';

class TipExample extends Equatable {
  const TipExample({required this.target, required this.label});

  final String target;
  final String label;

  @override
  List<Object?> get props => [target, label];
}

import 'package:equatable/equatable.dart';

class LeagueMember extends Equatable {
  const LeagueMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.weeklyXp,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String initials;
  final int weeklyXp;
  final bool isCurrentUser;

  @override
  List<Object?> get props => [id, name, initials, weeklyXp, isCurrentUser];
}

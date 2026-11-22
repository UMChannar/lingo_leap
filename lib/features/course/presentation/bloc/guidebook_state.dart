import 'package:equatable/equatable.dart';
import 'package:lingo_leap/core/error/failures.dart';
import 'package:lingo_leap/features/course/domain/entities/unit_guidebook.dart';

enum GuidebookStatus { initial, loading, success, failure }

final class GuidebookState extends Equatable {
  const GuidebookState({
    this.status = GuidebookStatus.initial,
    this.guidebook,
    this.failure,
  });

  final GuidebookStatus status;
  final UnitGuidebook? guidebook;
  final Failure? failure;

  @override
  List<Object?> get props => [status, guidebook, failure];
}

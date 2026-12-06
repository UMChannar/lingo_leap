import 'package:lingo_leap/core/error/result.dart';
import 'package:lingo_leap/features/profile/domain/entities/profile_summary.dart';

abstract interface class ProfileRepository {
  Stream<Result<ProfileSummary>> watchProfile();
}

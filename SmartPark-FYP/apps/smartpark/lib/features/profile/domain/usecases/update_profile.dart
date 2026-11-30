import 'package:smartpark/features/profile/domain/entities/user_profile.dart';
import 'package:smartpark/features/profile/domain/repositories/user_profile_repository.dart';

class UpdateProfile {
  const UpdateProfile(this.repository);

  final UserProfileRepository repository;

  Future<UserProfile> call(UserProfile profile) {
    throw UnimplementedError(
      'UpdateProfile.call is not implemented in Phase 1.',
    );
  }
}

import 'package:smartpark/features/profile/domain/entities/user_profile.dart';
import 'package:smartpark/features/profile/domain/repositories/user_profile_repository.dart';

class GetProfile {
  const GetProfile(this.repository);

  final UserProfileRepository repository;

  Future<UserProfile> call(String userId) {
    throw UnimplementedError('GetProfile.call is not implemented in Phase 1.');
  }
}

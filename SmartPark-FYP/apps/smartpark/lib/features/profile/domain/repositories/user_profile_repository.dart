import 'package:smartpark/features/profile/domain/entities/user_profile.dart';

abstract interface class UserProfileRepository {
  Future<UserProfile> getProfile(String userId);
}

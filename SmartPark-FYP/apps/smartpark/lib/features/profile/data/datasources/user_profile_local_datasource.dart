import 'package:smartpark/features/profile/data/models/user_profile_model.dart';

class UserProfileLocalDataSource {
  const UserProfileLocalDataSource();

  Future<void> cache(List<UserProfileModel> items) {
    throw UnimplementedError(
      'UserProfileLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}

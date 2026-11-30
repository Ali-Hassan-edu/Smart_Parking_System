import 'package:smartpark/features/users/data/models/user_model.dart';

class UserLocalDataSource {
  const UserLocalDataSource();

  Future<void> cache(List<UserModel> items) {
    throw UnimplementedError(
      'UserLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}

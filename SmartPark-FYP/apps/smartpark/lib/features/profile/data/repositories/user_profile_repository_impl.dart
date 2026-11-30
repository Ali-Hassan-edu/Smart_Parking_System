import 'package:smartpark/features/profile/data/datasources/user_profile_local_datasource.dart';
import 'package:smartpark/features/profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:smartpark/features/profile/domain/entities/user_profile.dart';
import 'package:smartpark/features/profile/domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  const UserProfileRepositoryImpl({required this.remote, required this.local});

  final UserProfileRemoteDataSource remote;
  final UserProfileLocalDataSource local;

  @override
  Future<UserProfile> getProfile(String userId) {
    throw UnimplementedError(
      'UserProfileRepository.getProfile is not implemented in Phase 1.',
    );
  }
}

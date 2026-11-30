import 'package:smartpark/features/users/data/datasources/user_local_datasource.dart';
import 'package:smartpark/features/users/data/datasources/user_remote_datasource.dart';
import 'package:smartpark/features/users/domain/entities/user.dart';
import 'package:smartpark/features/users/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl({required this.remote, required this.local});

  final UserRemoteDataSource remote;
  final UserLocalDataSource local;

  @override
  Future<User> getUser(String userId) {
    throw UnimplementedError(
      'UserRepository.getUser is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<User>> listUsers() {
    throw UnimplementedError(
      'UserRepository.listUsers is not implemented in Phase 1.',
    );
  }
}

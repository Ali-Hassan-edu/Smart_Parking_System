import 'package:smartpark/features/users/domain/entities/user.dart';
import 'package:smartpark/features/users/domain/repositories/user_repository.dart';

class GetUser {
  const GetUser(this.repository);

  final UserRepository repository;

  Future<User> call(String userId) {
    throw UnimplementedError('GetUser.call is not implemented in Phase 1.');
  }
}

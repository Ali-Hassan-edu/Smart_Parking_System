import 'package:smartpark/features/users/domain/entities/user.dart';
import 'package:smartpark/features/users/domain/repositories/user_repository.dart';

class ListUsers {
  const ListUsers(this.repository);

  final UserRepository repository;

  Future<List<User>> call() {
    throw UnimplementedError('ListUsers.call is not implemented in Phase 1.');
  }
}

import 'package:smartpark/features/users/domain/entities/user.dart';

abstract interface class UserRepository {
  Future<User> getUser(String userId);
  Future<List<User>> listUsers();
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/users/data/datasources/user_local_datasource.dart';
import 'package:smartpark/features/users/data/datasources/user_remote_datasource.dart';
import 'package:smartpark/features/users/data/repositories/user_repository_impl.dart';
import 'package:smartpark/features/users/domain/repositories/user_repository.dart';
import 'package:smartpark/features/users/presentation/states/user_state.dart';
import 'package:smartpark/features/users/domain/usecases/get_user.dart';
import 'package:smartpark/features/users/domain/usecases/list_users.dart';

final getUserProvider = Provider<GetUser>((ref) {
  return GetUser(ref.watch(userRepositoryProvider));
});

final listUsersProvider = Provider<ListUsers>((ref) {
  return ListUsers(ref.watch(userRepositoryProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(
    remote: UserRemoteDataSource(ref.watch(apiClientProvider)),
    local: const UserLocalDataSource(),
  );
});

class UserController extends Notifier<UserState> {
  @override
  UserState build() => const UserState.initial();

  void markUnavailable() {
    state = const UserState(
      errorMessage: 'users is not implemented in Phase 1.',
    );
  }
}

final userControllerProvider = NotifierProvider<UserController, UserState>(
  UserController.new,
);

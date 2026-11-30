import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/roles/data/datasources/user_role_definition_local_datasource.dart';
import 'package:smartpark/features/roles/data/datasources/user_role_definition_remote_datasource.dart';
import 'package:smartpark/features/roles/data/repositories/user_role_definition_repository_impl.dart';
import 'package:smartpark/features/roles/domain/repositories/user_role_definition_repository.dart';
import 'package:smartpark/features/roles/presentation/states/user_role_definition_state.dart';
import 'package:smartpark/features/roles/domain/usecases/list_roles.dart';

final listRolesProvider = Provider<ListRoles>((ref) {
  return ListRoles(ref.watch(userRoleDefinitionRepositoryProvider));
});

final userRoleDefinitionRepositoryProvider =
    Provider<UserRoleDefinitionRepository>((ref) {
      return UserRoleDefinitionRepositoryImpl(
        remote: UserRoleDefinitionRemoteDataSource(
          ref.watch(apiClientProvider),
        ),
        local: const UserRoleDefinitionLocalDataSource(),
      );
    });

class UserRoleDefinitionController extends Notifier<UserRoleDefinitionState> {
  @override
  UserRoleDefinitionState build() => const UserRoleDefinitionState.initial();

  void markUnavailable() {
    state = const UserRoleDefinitionState(
      errorMessage: 'roles is not implemented in Phase 1.',
    );
  }
}

final userRoleDefinitionControllerProvider =
    NotifierProvider<UserRoleDefinitionController, UserRoleDefinitionState>(
      UserRoleDefinitionController.new,
    );

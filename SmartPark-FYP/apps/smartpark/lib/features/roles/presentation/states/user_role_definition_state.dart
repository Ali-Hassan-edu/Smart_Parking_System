class UserRoleDefinitionState {
  const UserRoleDefinitionState({this.isLoading = false, this.errorMessage});

  const UserRoleDefinitionState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

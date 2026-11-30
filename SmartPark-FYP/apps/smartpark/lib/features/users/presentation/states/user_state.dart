class UserState {
  const UserState({this.isLoading = false, this.errorMessage});

  const UserState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

class UserProfileState {
  const UserProfileState({this.isLoading = false, this.errorMessage});

  const UserProfileState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

class AdminOverviewState {
  const AdminOverviewState({this.isLoading = false, this.errorMessage});

  const AdminOverviewState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

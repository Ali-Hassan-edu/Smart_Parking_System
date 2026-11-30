class DriverOverviewState {
  const DriverOverviewState({this.isLoading = false, this.errorMessage});

  const DriverOverviewState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

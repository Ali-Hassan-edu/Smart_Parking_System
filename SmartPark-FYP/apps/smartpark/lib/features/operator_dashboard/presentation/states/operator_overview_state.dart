class OperatorOverviewState {
  const OperatorOverviewState({this.isLoading = false, this.errorMessage});

  const OperatorOverviewState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

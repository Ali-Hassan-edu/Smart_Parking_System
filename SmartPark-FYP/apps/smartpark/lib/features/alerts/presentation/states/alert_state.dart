class AlertState {
  const AlertState({this.isLoading = false, this.errorMessage});

  const AlertState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

class GateState {
  const GateState({this.isLoading = false, this.errorMessage});

  const GateState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

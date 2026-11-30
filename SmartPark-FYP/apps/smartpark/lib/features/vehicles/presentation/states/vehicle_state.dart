class VehicleState {
  const VehicleState({this.isLoading = false, this.errorMessage});

  const VehicleState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

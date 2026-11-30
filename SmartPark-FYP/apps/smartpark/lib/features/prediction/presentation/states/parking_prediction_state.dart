class ParkingPredictionState {
  const ParkingPredictionState({this.isLoading = false, this.errorMessage});

  const ParkingPredictionState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

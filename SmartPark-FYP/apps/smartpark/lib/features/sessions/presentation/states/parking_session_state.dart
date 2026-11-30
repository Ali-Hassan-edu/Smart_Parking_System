class ParkingSessionState {
  const ParkingSessionState({this.isLoading = false, this.errorMessage});

  const ParkingSessionState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

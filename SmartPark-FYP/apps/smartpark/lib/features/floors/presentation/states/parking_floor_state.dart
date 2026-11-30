class ParkingFloorState {
  const ParkingFloorState({this.isLoading = false, this.errorMessage});

  const ParkingFloorState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

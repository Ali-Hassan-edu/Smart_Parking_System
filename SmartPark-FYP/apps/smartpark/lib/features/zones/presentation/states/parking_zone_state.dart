class ParkingZoneState {
  const ParkingZoneState({this.isLoading = false, this.errorMessage});

  const ParkingZoneState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

class ParkingFacilityState {
  const ParkingFacilityState({this.isLoading = false, this.errorMessage});

  const ParkingFacilityState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

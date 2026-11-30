class ParkingSlotState {
  const ParkingSlotState({this.isLoading = false, this.errorMessage});

  const ParkingSlotState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

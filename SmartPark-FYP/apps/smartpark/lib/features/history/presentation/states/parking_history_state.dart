class ParkingHistoryState {
  const ParkingHistoryState({this.isLoading = false, this.errorMessage});

  const ParkingHistoryState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

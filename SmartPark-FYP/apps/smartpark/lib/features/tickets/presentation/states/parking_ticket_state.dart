class ParkingTicketState {
  const ParkingTicketState({this.isLoading = false, this.errorMessage});

  const ParkingTicketState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

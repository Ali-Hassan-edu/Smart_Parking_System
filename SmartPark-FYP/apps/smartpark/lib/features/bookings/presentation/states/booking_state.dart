class BookingState {
  const BookingState({this.isLoading = false, this.errorMessage});

  const BookingState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

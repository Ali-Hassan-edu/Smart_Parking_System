class PaymentState {
  const PaymentState({this.isLoading = false, this.errorMessage});

  const PaymentState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

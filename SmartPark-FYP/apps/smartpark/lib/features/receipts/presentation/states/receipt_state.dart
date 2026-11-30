class ReceiptState {
  const ReceiptState({this.isLoading = false, this.errorMessage});

  const ReceiptState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

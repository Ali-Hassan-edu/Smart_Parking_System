class WalletState {
  const WalletState({this.isLoading = false, this.errorMessage});

  const WalletState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

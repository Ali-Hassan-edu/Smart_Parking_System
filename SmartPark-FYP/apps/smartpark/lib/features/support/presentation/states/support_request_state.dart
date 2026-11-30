class SupportRequestState {
  const SupportRequestState({this.isLoading = false, this.errorMessage});

  const SupportRequestState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

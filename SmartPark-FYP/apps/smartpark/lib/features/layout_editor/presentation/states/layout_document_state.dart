class LayoutDocumentState {
  const LayoutDocumentState({this.isLoading = false, this.errorMessage});

  const LayoutDocumentState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

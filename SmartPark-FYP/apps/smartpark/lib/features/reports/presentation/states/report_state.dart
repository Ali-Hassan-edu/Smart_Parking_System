class ReportState {
  const ReportState({this.isLoading = false, this.errorMessage});

  const ReportState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

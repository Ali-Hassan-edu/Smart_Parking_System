class AuditLogState {
  const AuditLogState({this.isLoading = false, this.errorMessage});

  const AuditLogState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

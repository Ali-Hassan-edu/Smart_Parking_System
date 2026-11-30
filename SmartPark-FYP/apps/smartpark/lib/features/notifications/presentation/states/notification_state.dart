class NotificationState {
  const NotificationState({this.isLoading = false, this.errorMessage});

  const NotificationState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

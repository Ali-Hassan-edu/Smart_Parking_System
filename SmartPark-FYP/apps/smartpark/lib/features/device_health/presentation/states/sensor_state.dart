class SensorState {
  const SensorState({this.isLoading = false, this.errorMessage});

  const SensorState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

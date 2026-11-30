class OccupancySnapshotState {
  const OccupancySnapshotState({this.isLoading = false, this.errorMessage});

  const OccupancySnapshotState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

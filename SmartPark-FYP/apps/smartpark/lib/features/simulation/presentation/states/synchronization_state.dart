class SynchronizationState {
  const SynchronizationState({
    this.pendingCount = 0,
    this.isSynchronizing = false,
  });

  final int pendingCount;
  final bool isSynchronizing;
}

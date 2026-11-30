class GuidanceInstructionState {
  const GuidanceInstructionState({this.isLoading = false, this.errorMessage});

  const GuidanceInstructionState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

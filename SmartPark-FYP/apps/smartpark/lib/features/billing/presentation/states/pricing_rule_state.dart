class PricingRuleState {
  const PricingRuleState({this.isLoading = false, this.errorMessage});

  const PricingRuleState.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}

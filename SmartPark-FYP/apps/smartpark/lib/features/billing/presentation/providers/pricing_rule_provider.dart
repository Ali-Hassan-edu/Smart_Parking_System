import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/billing/data/datasources/pricing_rule_local_datasource.dart';
import 'package:smartpark/features/billing/data/datasources/pricing_rule_remote_datasource.dart';
import 'package:smartpark/features/billing/data/repositories/pricing_rule_repository_impl.dart';
import 'package:smartpark/features/billing/domain/repositories/pricing_rule_repository.dart';
import 'package:smartpark/features/billing/presentation/states/pricing_rule_state.dart';
import 'package:smartpark/features/billing/domain/usecases/list_pricing_rules.dart';
import 'package:smartpark/features/billing/domain/usecases/quote_fee.dart';

final listPricingRulesProvider = Provider<ListPricingRules>((ref) {
  return ListPricingRules(ref.watch(pricingRuleRepositoryProvider));
});

final quoteFeeProvider = Provider<QuoteFee>((ref) {
  return QuoteFee(ref.watch(pricingRuleRepositoryProvider));
});

final pricingRuleRepositoryProvider = Provider<PricingRuleRepository>((ref) {
  return PricingRuleRepositoryImpl(
    remote: PricingRuleRemoteDataSource(ref.watch(apiClientProvider)),
    local: const PricingRuleLocalDataSource(),
  );
});

class PricingRuleController extends Notifier<PricingRuleState> {
  @override
  PricingRuleState build() => const PricingRuleState.initial();

  void markUnavailable() {
    state = const PricingRuleState(
      errorMessage: 'billing is not implemented in Phase 1.',
    );
  }
}

final pricingRuleControllerProvider =
    NotifierProvider<PricingRuleController, PricingRuleState>(
      PricingRuleController.new,
    );

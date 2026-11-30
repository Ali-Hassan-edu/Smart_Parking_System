import 'package:smartpark/features/billing/domain/entities/pricing_rule.dart';
import 'package:smartpark/features/billing/domain/repositories/pricing_rule_repository.dart';

class ListPricingRules {
  const ListPricingRules(this.repository);

  final PricingRuleRepository repository;

  Future<List<PricingRule>> call(String facilityId) {
    throw UnimplementedError(
      'ListPricingRules.call is not implemented in Phase 1.',
    );
  }
}

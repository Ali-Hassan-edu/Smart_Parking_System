import 'package:smartpark/features/billing/domain/entities/pricing_rule.dart';
import 'package:smartpark/features/billing/domain/entities/fee_breakdown.dart';

abstract interface class PricingRuleRepository {
  Future<List<PricingRule>> listPricingRules(String facilityId);
  Future<FeeBreakdown> quoteFee(String sessionId);
}

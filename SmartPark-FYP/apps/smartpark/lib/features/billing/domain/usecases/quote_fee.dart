import 'package:smartpark/features/billing/domain/entities/fee_breakdown.dart';
import 'package:smartpark/features/billing/domain/repositories/pricing_rule_repository.dart';

class QuoteFee {
  const QuoteFee(this.repository);

  final PricingRuleRepository repository;

  Future<FeeBreakdown> call(String sessionId) {
    throw UnimplementedError('QuoteFee.call is not implemented in Phase 1.');
  }
}

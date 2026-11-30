import 'package:smartpark/features/billing/data/datasources/pricing_rule_local_datasource.dart';
import 'package:smartpark/features/billing/data/datasources/pricing_rule_remote_datasource.dart';
import 'package:smartpark/features/billing/domain/entities/fee_breakdown.dart';
import 'package:smartpark/features/billing/domain/entities/pricing_rule.dart';
import 'package:smartpark/features/billing/domain/repositories/pricing_rule_repository.dart';

class PricingRuleRepositoryImpl implements PricingRuleRepository {
  const PricingRuleRepositoryImpl({required this.remote, required this.local});

  final PricingRuleRemoteDataSource remote;
  final PricingRuleLocalDataSource local;

  @override
  Future<List<PricingRule>> listPricingRules(String facilityId) {
    throw UnimplementedError(
      'PricingRuleRepository.listPricingRules is not implemented in Phase 1.',
    );
  }

  @override
  Future<FeeBreakdown> quoteFee(String sessionId) {
    throw UnimplementedError(
      'PricingRuleRepository.quoteFee is not implemented in Phase 1.',
    );
  }
}

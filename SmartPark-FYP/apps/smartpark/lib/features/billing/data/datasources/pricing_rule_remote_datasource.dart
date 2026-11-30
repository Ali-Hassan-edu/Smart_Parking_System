import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/billing/data/models/pricing_rule_model.dart';

class PricingRuleRemoteDataSource {
  const PricingRuleRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<PricingRuleModel>> fetchAll() {
    throw UnimplementedError(
      'PricingRuleRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}

import { PricingRule } from './pricing.model.js';

export class PricingRuleRepository {
  async execute() {
    if (PricingRule.modelName !== 'PricingRule') {
      throw new Error('Unexpected PricingRule model.');
    }
    throw Object.assign(new Error('PricingRuleRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}

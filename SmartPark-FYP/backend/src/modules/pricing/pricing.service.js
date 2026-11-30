import { PricingRuleRepository } from './pricing.repository.js';

export class PricingRuleService {
  constructor(repository = new PricingRuleRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('PricingRuleService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}

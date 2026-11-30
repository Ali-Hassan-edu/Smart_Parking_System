import { WalletRepository } from './wallet.repository.js';

export class WalletService {
  constructor(repository = new WalletRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('WalletService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}

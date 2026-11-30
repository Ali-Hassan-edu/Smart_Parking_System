import { Wallet } from './wallet.model.js';

export class WalletRepository {
  async execute() {
    if (Wallet.modelName !== 'Wallet') {
      throw new Error('Unexpected Wallet model.');
    }
    throw Object.assign(new Error('WalletRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}

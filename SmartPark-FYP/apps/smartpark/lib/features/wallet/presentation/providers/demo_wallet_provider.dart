import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';

class DemoWallet {
  const DemoWallet({required this.balanceMinor, required this.currency});

  final int balanceMinor;
  final String currency;

  String get label {
    final major = balanceMinor / 100;
    return '$currency ${major.toStringAsFixed(2)}';
  }
}

final demoWalletProvider = FutureProvider<DemoWallet>((ref) async {
  ref.watch(authSessionControllerProvider);
  return SupabaseGateway.guard(() async {
    final client = SupabaseGateway.requireClient();
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw ApiException(message: 'Sign in to continue.', code: 'UNAUTHENTICATED');
    }
    final row = await client
        .from('wallets')
        .select('balance_minor, currency')
        .eq('user_id', userId)
        .single();
    return DemoWallet(
      balanceMinor: row['balance_minor'] as int? ?? 0,
      currency: '${row['currency'] ?? 'PKR'}',
    );
  });
});

final walletTransactionsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
      ref.watch(authSessionControllerProvider);
      ref.watch(demoWalletProvider);
      return SupabaseGateway.guard(() async {
        final client = SupabaseGateway.requireClient();
        final userId = client.auth.currentUser?.id;
        if (userId == null) {
          return [];
        }
        final rows = await client
            .from('wallet_transactions')
            .select('id, amount_minor, direction, kind, created_at')
            .eq('wallet_user_id', userId)
            .order('created_at', ascending: false)
            .limit(20);
        return [
          for (final row in rows) Map<String, dynamic>.from(row),
        ];
      });
    });

final addDemoFundsProvider = Provider<Future<void> Function(int)>((ref) {
  return (amountMinor) async {
    await SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client.rpc(
        'add_demo_funds',
        params: {
          'p_amount_minor': amountMinor,
          'p_idempotency_key': UuidUtils.eventId(),
        },
      );
    });
    ref.invalidate(demoWalletProvider);
  };
});

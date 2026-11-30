import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/admin_dashboard/data/datasources/admin_overview_local_datasource.dart';
import 'package:smartpark/features/admin_dashboard/data/datasources/admin_overview_remote_datasource.dart';
import 'package:smartpark/features/admin_dashboard/data/repositories/admin_overview_repository_impl.dart';
import 'package:smartpark/features/admin_dashboard/domain/repositories/admin_overview_repository.dart';
import 'package:smartpark/features/admin_dashboard/presentation/states/admin_overview_state.dart';
import 'package:smartpark/features/admin_dashboard/domain/usecases/load_admin_overview.dart';

final loadAdminOverviewProvider = Provider<LoadAdminOverview>((ref) {
  return LoadAdminOverview(ref.watch(adminOverviewRepositoryProvider));
});

final adminOverviewRepositoryProvider = Provider<AdminOverviewRepository>((
  ref,
) {
  return AdminOverviewRepositoryImpl(
    remote: AdminOverviewRemoteDataSource(ref.watch(apiClientProvider)),
    local: const AdminOverviewLocalDataSource(),
  );
});

class AdminOverviewController extends Notifier<AdminOverviewState> {
  @override
  AdminOverviewState build() => const AdminOverviewState.initial();

  void markUnavailable() {
    state = const AdminOverviewState(
      errorMessage: 'admin_dashboard is not implemented in Phase 1.',
    );
  }
}

final adminOverviewControllerProvider =
    NotifierProvider<AdminOverviewController, AdminOverviewState>(
      AdminOverviewController.new,
    );

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/driver_dashboard/data/datasources/driver_overview_local_datasource.dart';
import 'package:smartpark/features/driver_dashboard/data/datasources/driver_overview_remote_datasource.dart';
import 'package:smartpark/features/driver_dashboard/data/repositories/driver_overview_repository_impl.dart';
import 'package:smartpark/features/driver_dashboard/domain/repositories/driver_overview_repository.dart';
import 'package:smartpark/features/driver_dashboard/presentation/states/driver_overview_state.dart';
import 'package:smartpark/features/driver_dashboard/domain/usecases/load_driver_overview.dart';

final loadDriverOverviewProvider = Provider<LoadDriverOverview>((ref) {
  return LoadDriverOverview(ref.watch(driverOverviewRepositoryProvider));
});

final driverOverviewRepositoryProvider = Provider<DriverOverviewRepository>((
  ref,
) {
  return DriverOverviewRepositoryImpl(
    remote: DriverOverviewRemoteDataSource(ref.watch(apiClientProvider)),
    local: const DriverOverviewLocalDataSource(),
  );
});

class DriverOverviewController extends Notifier<DriverOverviewState> {
  @override
  DriverOverviewState build() => const DriverOverviewState.initial();

  void markUnavailable() {
    state = const DriverOverviewState(
      errorMessage: 'driver_dashboard is not implemented in Phase 1.',
    );
  }
}

final driverOverviewControllerProvider =
    NotifierProvider<DriverOverviewController, DriverOverviewState>(
      DriverOverviewController.new,
    );

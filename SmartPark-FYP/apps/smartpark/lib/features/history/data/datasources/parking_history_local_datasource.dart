import 'package:smartpark/features/history/data/models/parking_history_model.dart';

class ParkingHistoryLocalDataSource {
  const ParkingHistoryLocalDataSource();

  Future<void> cache(List<ParkingHistoryModel> items) {
    throw UnimplementedError(
      'ParkingHistoryLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}

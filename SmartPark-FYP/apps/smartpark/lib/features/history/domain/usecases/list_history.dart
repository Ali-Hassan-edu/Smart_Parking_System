import 'package:smartpark/features/history/domain/entities/parking_history.dart';
import 'package:smartpark/features/history/domain/repositories/parking_history_repository.dart';

class ListHistory {
  const ListHistory(this.repository);

  final ParkingHistoryRepository repository;

  Future<List<ParkingHistory>> call(String userId) {
    throw UnimplementedError('ListHistory.call is not implemented in Phase 1.');
  }
}

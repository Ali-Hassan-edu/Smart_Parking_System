import 'package:smartpark/features/history/domain/entities/parking_history.dart';

abstract interface class ParkingHistoryRepository {
  Future<List<ParkingHistory>> listHistory(String userId);
}

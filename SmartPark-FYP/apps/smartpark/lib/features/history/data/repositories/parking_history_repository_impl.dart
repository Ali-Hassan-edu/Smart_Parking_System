import 'package:smartpark/features/history/data/datasources/parking_history_local_datasource.dart';
import 'package:smartpark/features/history/data/datasources/parking_history_remote_datasource.dart';
import 'package:smartpark/features/history/domain/entities/parking_history.dart';
import 'package:smartpark/features/history/domain/repositories/parking_history_repository.dart';

class ParkingHistoryRepositoryImpl implements ParkingHistoryRepository {
  const ParkingHistoryRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ParkingHistoryRemoteDataSource remote;
  final ParkingHistoryLocalDataSource local;

  @override
  Future<List<ParkingHistory>> listHistory(String userId) {
    throw UnimplementedError(
      'ParkingHistoryRepository.listHistory is not implemented in Phase 1.',
    );
  }
}

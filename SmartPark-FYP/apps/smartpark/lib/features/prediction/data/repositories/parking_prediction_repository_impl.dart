import 'package:smartpark/features/prediction/data/datasources/parking_prediction_local_datasource.dart';
import 'package:smartpark/features/prediction/data/datasources/parking_prediction_remote_datasource.dart';
import 'package:smartpark/features/prediction/domain/entities/parking_prediction.dart';
import 'package:smartpark/features/prediction/domain/repositories/parking_prediction_repository.dart';

class ParkingPredictionRepositoryImpl implements ParkingPredictionRepository {
  const ParkingPredictionRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ParkingPredictionRemoteDataSource remote;
  final ParkingPredictionLocalDataSource local;

  @override
  Future<List<ParkingPrediction>> listPredictions(String facilityId) {
    throw UnimplementedError(
      'ParkingPredictionRepository.listPredictions is not implemented in Phase 1.',
    );
  }
}

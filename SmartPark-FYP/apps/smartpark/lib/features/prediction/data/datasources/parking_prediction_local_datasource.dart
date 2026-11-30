import 'package:smartpark/features/prediction/data/models/parking_prediction_model.dart';

class ParkingPredictionLocalDataSource {
  const ParkingPredictionLocalDataSource();

  Future<void> cache(List<ParkingPredictionModel> items) {
    throw UnimplementedError(
      'ParkingPredictionLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}

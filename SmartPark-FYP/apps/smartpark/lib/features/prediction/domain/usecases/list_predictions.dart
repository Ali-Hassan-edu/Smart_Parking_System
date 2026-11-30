import 'package:smartpark/features/prediction/domain/entities/parking_prediction.dart';
import 'package:smartpark/features/prediction/domain/repositories/parking_prediction_repository.dart';

class ListPredictions {
  const ListPredictions(this.repository);

  final ParkingPredictionRepository repository;

  Future<List<ParkingPrediction>> call(String facilityId) {
    throw UnimplementedError(
      'ListPredictions.call is not implemented in Phase 1.',
    );
  }
}

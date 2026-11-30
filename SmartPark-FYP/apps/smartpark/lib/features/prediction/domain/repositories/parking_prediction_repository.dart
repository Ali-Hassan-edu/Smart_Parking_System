import 'package:smartpark/features/prediction/domain/entities/parking_prediction.dart';

abstract interface class ParkingPredictionRepository {
  Future<List<ParkingPrediction>> listPredictions(String facilityId);
}

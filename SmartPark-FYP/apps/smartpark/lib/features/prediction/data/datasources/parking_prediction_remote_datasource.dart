import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/prediction/data/models/parking_prediction_model.dart';

class ParkingPredictionRemoteDataSource {
  const ParkingPredictionRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingPredictionModel>> fetchAll() {
    throw UnimplementedError(
      'ParkingPredictionRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}

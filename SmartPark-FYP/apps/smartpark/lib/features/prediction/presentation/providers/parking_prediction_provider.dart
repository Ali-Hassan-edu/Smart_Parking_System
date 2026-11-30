import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/prediction/data/datasources/parking_prediction_local_datasource.dart';
import 'package:smartpark/features/prediction/data/datasources/parking_prediction_remote_datasource.dart';
import 'package:smartpark/features/prediction/data/repositories/parking_prediction_repository_impl.dart';
import 'package:smartpark/features/prediction/domain/repositories/parking_prediction_repository.dart';
import 'package:smartpark/features/prediction/presentation/states/parking_prediction_state.dart';
import 'package:smartpark/features/prediction/domain/usecases/list_predictions.dart';

final listPredictionsProvider = Provider<ListPredictions>((ref) {
  return ListPredictions(ref.watch(parkingPredictionRepositoryProvider));
});

final parkingPredictionRepositoryProvider =
    Provider<ParkingPredictionRepository>((ref) {
      return ParkingPredictionRepositoryImpl(
        remote: ParkingPredictionRemoteDataSource(ref.watch(apiClientProvider)),
        local: const ParkingPredictionLocalDataSource(),
      );
    });

class ParkingPredictionController extends Notifier<ParkingPredictionState> {
  @override
  ParkingPredictionState build() => const ParkingPredictionState.initial();

  void markUnavailable() {
    state = const ParkingPredictionState(
      errorMessage: 'prediction is not implemented in Phase 1.',
    );
  }
}

final parkingPredictionControllerProvider =
    NotifierProvider<ParkingPredictionController, ParkingPredictionState>(
      ParkingPredictionController.new,
    );

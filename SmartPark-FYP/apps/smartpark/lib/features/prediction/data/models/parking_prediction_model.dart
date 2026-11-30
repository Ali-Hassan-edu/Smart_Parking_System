import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/prediction/domain/entities/parking_prediction.dart';

class ParkingPredictionModel {
  const ParkingPredictionModel({
    required this.id,
    required this.facilityId,
    required this.weekday,
    required this.hour,
    required this.predictedOccupancyBasisPoints,
    required this.generatedAt,
  });

  final String id;
  final String facilityId;
  final int weekday;
  final int hour;
  final int predictedOccupancyBasisPoints;
  final DateTime generatedAt;

  factory ParkingPredictionModel.fromJson(Map<String, dynamic> json) {
    return ParkingPredictionModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      weekday: Json.integer(json, 'weekday'),
      hour: Json.integer(json, 'hour'),
      predictedOccupancyBasisPoints: Json.integer(
        json,
        'predictedOccupancyBasisPoints',
      ),
      generatedAt: Json.utc(json, 'generatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'weekday': weekday,
    'hour': hour,
    'predictedOccupancyBasisPoints': predictedOccupancyBasisPoints,
    'generatedAt': generatedAt.toUtc().toIso8601String(),
  };

  ParkingPrediction toEntity() {
    return ParkingPrediction(
      id: id,
      facilityId: facilityId,
      weekday: weekday,
      hour: hour,
      predictedOccupancyBasisPoints: predictedOccupancyBasisPoints,
      generatedAt: generatedAt,
    );
  }
}

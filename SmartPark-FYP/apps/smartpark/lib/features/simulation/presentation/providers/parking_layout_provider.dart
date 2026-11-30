import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/features/simulation/domain/entities/parking_layout.dart';

final parkingLayoutProvider = Provider<ParkingLayout>(
  (ref) => ParkingLayout.demonstration,
);

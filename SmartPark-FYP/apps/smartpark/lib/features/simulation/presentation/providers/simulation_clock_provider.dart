import 'package:flutter_riverpod/flutter_riverpod.dart';

final simulationNowProvider = Provider<DateTime>(
  (ref) => DateTime.utc(2026, 1, 1),
);

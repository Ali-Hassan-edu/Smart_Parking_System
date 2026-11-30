import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/services/clock_service.dart';

final clockServiceProvider = Provider<ClockService>(
  (ref) => const ClockService(),
);

import 'package:smartpark/features/tickets/data/models/parking_ticket_model.dart';

class ParkingTicketLocalDataSource {
  const ParkingTicketLocalDataSource();

  Future<void> cache(List<ParkingTicketModel> items) {
    throw UnimplementedError(
      'ParkingTicketLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}

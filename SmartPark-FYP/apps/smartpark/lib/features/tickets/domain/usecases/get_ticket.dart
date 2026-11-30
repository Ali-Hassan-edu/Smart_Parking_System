import 'package:smartpark/features/tickets/domain/entities/parking_ticket.dart';
import 'package:smartpark/features/tickets/domain/repositories/parking_ticket_repository.dart';

class GetTicket {
  const GetTicket(this.repository);

  final ParkingTicketRepository repository;

  Future<ParkingTicket> call(String bookingId) {
    return repository.getTicket(bookingId);
  }
}

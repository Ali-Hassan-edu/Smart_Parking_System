import 'package:smartpark/features/tickets/domain/entities/parking_ticket.dart';

abstract interface class ParkingTicketRepository {
  Future<ParkingTicket> getTicket(String bookingId);
}

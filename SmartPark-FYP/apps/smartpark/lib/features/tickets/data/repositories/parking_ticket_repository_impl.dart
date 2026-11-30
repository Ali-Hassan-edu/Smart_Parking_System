import 'package:smartpark/features/tickets/data/datasources/parking_ticket_local_datasource.dart';
import 'package:smartpark/features/tickets/data/datasources/parking_ticket_remote_datasource.dart';
import 'package:smartpark/features/tickets/domain/entities/parking_ticket.dart';
import 'package:smartpark/features/tickets/domain/repositories/parking_ticket_repository.dart';

class ParkingTicketRepositoryImpl implements ParkingTicketRepository {
  const ParkingTicketRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ParkingTicketRemoteDataSource remote;
  final ParkingTicketLocalDataSource local;

  @override
  Future<ParkingTicket> getTicket(String bookingId) async {
    return (await remote.fetchForBooking(bookingId)).toEntity();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/tickets/domain/entities/parking_ticket.dart';
import 'package:smartpark/features/tickets/data/datasources/parking_ticket_local_datasource.dart';
import 'package:smartpark/features/tickets/data/datasources/parking_ticket_remote_datasource.dart';
import 'package:smartpark/features/tickets/data/repositories/parking_ticket_repository_impl.dart';
import 'package:smartpark/features/tickets/domain/repositories/parking_ticket_repository.dart';
import 'package:smartpark/features/tickets/presentation/states/parking_ticket_state.dart';
import 'package:smartpark/features/tickets/domain/usecases/get_ticket.dart';

final getTicketProvider = Provider<GetTicket>((ref) {
  return GetTicket(ref.watch(parkingTicketRepositoryProvider));
});

final parkingTicketRepositoryProvider = Provider<ParkingTicketRepository>((
  ref,
) {
  return ParkingTicketRepositoryImpl(
    remote: ParkingTicketRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingTicketLocalDataSource(),
  );
});

class ParkingTicketController extends Notifier<ParkingTicketState> {
  @override
  ParkingTicketState build() => const ParkingTicketState.initial();

  void markUnavailable() {
    state = const ParkingTicketState(
      errorMessage: 'tickets is not implemented in Phase 1.',
    );
  }
}

final ticketProvider = FutureProvider.family<ParkingTicket, String>((
  ref,
  bookingId,
) {
  return ref.watch(getTicketProvider).call(bookingId);
});

final parkingTicketControllerProvider =
    NotifierProvider<ParkingTicketController, ParkingTicketState>(
      ParkingTicketController.new,
    );

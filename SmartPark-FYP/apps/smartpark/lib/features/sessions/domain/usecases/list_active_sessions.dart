import 'package:smartpark/features/sessions/domain/entities/parking_session.dart';
import 'package:smartpark/features/sessions/domain/repositories/parking_session_repository.dart';

class ListActiveSessions {
  const ListActiveSessions(this.repository);

  final ParkingSessionRepository repository;

  Future<List<ParkingSession>> call(String facilityId) {
    throw UnimplementedError(
      'ListActiveSessions.call is not implemented in Phase 1.',
    );
  }
}

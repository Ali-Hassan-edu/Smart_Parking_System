import 'package:smartpark/features/sessions/domain/entities/parking_session.dart';
import 'package:smartpark/features/sessions/domain/repositories/parking_session_repository.dart';

class GetSession {
  const GetSession(this.repository);

  final ParkingSessionRepository repository;

  Future<ParkingSession> call(String sessionId) {
    throw UnimplementedError('GetSession.call is not implemented in Phase 1.');
  }
}

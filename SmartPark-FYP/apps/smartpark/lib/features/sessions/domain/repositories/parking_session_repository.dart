import 'package:smartpark/features/sessions/domain/entities/parking_session.dart';

abstract interface class ParkingSessionRepository {
  Future<ParkingSession> getSession(String sessionId);
  Future<List<ParkingSession>> listActiveSessions(String facilityId);
}

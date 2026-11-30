import 'package:smartpark/features/sessions/data/datasources/parking_session_local_datasource.dart';
import 'package:smartpark/features/sessions/data/datasources/parking_session_remote_datasource.dart';
import 'package:smartpark/features/sessions/domain/entities/parking_session.dart';
import 'package:smartpark/features/sessions/domain/repositories/parking_session_repository.dart';

class ParkingSessionRepositoryImpl implements ParkingSessionRepository {
  const ParkingSessionRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ParkingSessionRemoteDataSource remote;
  final ParkingSessionLocalDataSource local;

  @override
  Future<ParkingSession> getSession(String sessionId) {
    throw UnimplementedError(
      'ParkingSessionRepository.getSession is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<ParkingSession>> listActiveSessions(String facilityId) {
    throw UnimplementedError(
      'ParkingSessionRepository.listActiveSessions is not implemented in Phase 1.',
    );
  }
}

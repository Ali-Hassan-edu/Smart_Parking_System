import 'package:smartpark/features/authentication/data/datasources/auth_session_local_datasource.dart';
import 'package:smartpark/features/authentication/data/datasources/auth_session_remote_datasource.dart';
import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/domain/repositories/auth_session_repository.dart';

class AuthSessionRepositoryImpl implements AuthSessionRepository {
  const AuthSessionRepositoryImpl({required this.remote, required this.local});

  final AuthSessionRemoteDataSource remote;
  final AuthSessionLocalDataSource local;

  @override
  Future<AuthSession> login(LoginCredentials credentials) async {
    final session = await remote.login(credentials);
    await local.save(session);
    return session.toEntity();
  }

  @override
  Future<AuthSession> register(LoginCredentials credentials) async {
    final session = await remote.register(credentials);
    await local.save(session);
    return session.toEntity();
  }

  @override
  Future<AuthSession?> restore() async {
    final session = await remote.restore();
    if (session == null) {
      return null;
    }
    await local.save(session);
    return session.toEntity();
  }

  @override
  Future<void> logout() async {
    try {
      await remote.logout();
    } catch (_) {
      // The client discards the local session even when the network is down.
    }
    await local.clear();
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return remote.sendPasswordReset(email);
  }
}

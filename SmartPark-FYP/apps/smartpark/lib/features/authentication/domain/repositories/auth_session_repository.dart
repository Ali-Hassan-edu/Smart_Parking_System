import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';

abstract interface class AuthSessionRepository {
  Future<AuthSession> login(LoginCredentials credentials);
  Future<AuthSession> register(LoginCredentials credentials);
  Future<AuthSession?> restore();
  Future<void> logout();
  Future<void> sendPasswordReset(String email);
}

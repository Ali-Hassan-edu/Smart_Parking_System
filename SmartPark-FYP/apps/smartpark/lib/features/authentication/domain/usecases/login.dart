import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/domain/repositories/auth_session_repository.dart';

class Login {
  const Login(this.repository);

  final AuthSessionRepository repository;

  Future<AuthSession> call(LoginCredentials credentials) {
    return repository.login(credentials);
  }
}

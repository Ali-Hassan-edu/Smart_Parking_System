import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/authentication/data/models/auth_session_model.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';

class AuthSessionRemoteDataSource {
  const AuthSessionRemoteDataSource(this.client);

  final ApiClient client;

  Future<AuthSessionModel> login(LoginCredentials credentials) async {
    final data = await client.requestData(
      'POST',
      '/api/auth/login',
      body: {'email': credentials.email, 'password': credentials.password},
    );
    return AuthSessionModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<AuthSessionModel> register(LoginCredentials credentials) async {
    final data = await client.requestData(
      'POST',
      '/api/auth/register',
      body: {
        'email': credentials.email,
        'password': credentials.password,
        'fullName': credentials.fullName,
      },
    );
    return AuthSessionModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<void> logout() async {
    await client.requestData('POST', '/api/auth/logout');
  }
}

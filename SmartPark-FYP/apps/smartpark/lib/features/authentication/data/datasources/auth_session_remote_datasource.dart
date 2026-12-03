import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/data/models/auth_session_model.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';

class AuthSessionRemoteDataSource {
  const AuthSessionRemoteDataSource();

  Future<AuthSessionModel> login(LoginCredentials credentials) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client.auth.signInWithPassword(
        email: credentials.email.trim(),
        password: credentials.password,
      );
      return _currentProfile(client);
    });
  }

  Future<AuthSessionModel> register(LoginCredentials credentials) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final email = credentials.email.trim();
      final response = await client.auth.signUp(
        email: email,
        password: credentials.password,
        data: {'full_name': credentials.fullName ?? ''},
      );
      if (response.session == null) {
        await client.auth.signInWithPassword(
          email: email,
          password: credentials.password,
        );
      }
      return _currentProfile(client);
    });
  }

  Future<AuthSessionModel?> restore() async {
    final client = SupabaseGateway.requireClientOrNull();
    if (client == null || client.auth.currentSession == null) {
      return null;
    }
    try {
      return await _currentProfile(client);
    } on ApiException {
      return null;
    }
  }

  Future<void> logout() async {
    final client = SupabaseGateway.requireClientOrNull();
    if (client == null) {
      return;
    }
    await client.auth.signOut();
  }

  Future<void> sendPasswordReset(String email) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client.auth.resetPasswordForEmail(email.trim());
    });
  }

  Future<AuthSessionModel> _currentProfile(SupabaseClient client) async {
    final session = client.auth.currentSession;
    final user = client.auth.currentUser;
    if (session == null || user == null) {
      throw ApiException(
        message: 'Sign in to continue.',
        code: 'UNAUTHENTICATED',
      );
    }
    final row = await client
        .from('profiles')
        .select('id, email, full_name, role, status')
        .eq('id', user.id)
        .single();
    if (row['status'] == 'blocked') {
      await client.auth.signOut();
      throw ApiException(
        message: 'This account is blocked.',
        code: 'ACCOUNT_BLOCKED',
      );
    }
    final roleName = '${row['role']}';
    final role = UserRole.values.byName(roleName);
    final expiresAt = session.expiresAt == null
        ? DateTime.now().toUtc().add(const Duration(hours: 1))
        : DateTime.fromMillisecondsSinceEpoch(
            session.expiresAt! * 1000,
            isUtc: true,
          );
    return AuthSessionModel(
      userId: user.id,
      role: role,
      expiresAt: expiresAt,
      token: session.accessToken,
      email: '${row['email'] ?? user.email ?? ''}',
      fullName: '${row['full_name'] ?? ''}',
    );
  }
}

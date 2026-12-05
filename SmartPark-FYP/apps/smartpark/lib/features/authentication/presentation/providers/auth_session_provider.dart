import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/core/providers/storage_provider.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/data/datasources/auth_session_local_datasource.dart';
import 'package:smartpark/features/authentication/data/datasources/auth_session_remote_datasource.dart';
import 'package:smartpark/features/authentication/data/repositories/auth_session_repository_impl.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/domain/repositories/auth_session_repository.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';
import 'package:smartpark/features/authentication/domain/usecases/login.dart';
import 'package:smartpark/features/authentication/domain/usecases/register_account.dart';
import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final loginProvider = Provider<Login>((ref) {
  return Login(ref.watch(authSessionRepositoryProvider));
});

final registerAccountProvider = Provider<RegisterAccount>((ref) {
  return RegisterAccount(ref.watch(authSessionRepositoryProvider));
});

final authSessionRepositoryProvider = Provider<AuthSessionRepository>((ref) {
  return AuthSessionRepositoryImpl(
    remote: const AuthSessionRemoteDataSource(),
    local: AuthSessionLocalDataSource(ref.watch(secureStorageProvider)),
  );
});

class AuthSessionController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    final subscription = SupabaseGateway.requireClientOrNull()
        ?.auth
        .onAuthStateChange
        .listen(
          (event) {
            final previous = state.session;
            final session = event.session;
            if (event.event == AuthChangeEvent.signedOut && previous != null) {
              ref.read(sessionTokenProvider).value = null;
              state = const AuthSessionState();
            } else if (event.event == AuthChangeEvent.tokenRefreshed &&
                previous != null &&
                session != null &&
                session.user.id == previous.userId) {
              final expiry = session.expiresAt;
              if (expiry == null) return;
              ref.read(sessionTokenProvider).value = session.accessToken;
              state = AuthSessionState(
                session: AuthSession(
                  userId: previous.userId,
                  role: previous.role,
                  expiresAt: DateTime.fromMillisecondsSinceEpoch(
                    expiry * 1000,
                    isUtc: true,
                  ),
                  token: session.accessToken,
                  email: previous.email,
                  fullName: previous.fullName,
                ),
              );
            }
          },
          onError: (Object _) {
            // The SDK handles retries; do not treat a transient refresh error as logout.
          },
        );
    ref.onDispose(() {
      subscription?.cancel();
    });
    Future<void>.microtask(restore);
    return const AuthSessionState(isLoading: true);
  }

  Future<void> restore() async {
    try {
      final session = await ref.read(authSessionRepositoryProvider).restore();
      ref.read(sessionTokenProvider).value = session?.token;
      state = AuthSessionState(session: session);
    } catch (_) {
      ref.read(sessionTokenProvider).value = null;
      state = const AuthSessionState(
        errorMessage: 'Could not restore your session. Sign in again.',
      );
    }
  }

  Future<bool> login(
    LoginCredentials credentials, {
    bool staffOnly = false,
  }) async {
    state = AuthSessionState(session: state.session, isLoading: true);
    try {
      final session = await ref.read(loginProvider).call(credentials);
      if (staffOnly && session.role == UserRole.driver) {
        await ref.read(authSessionRepositoryProvider).logout();
        ref.read(sessionTokenProvider).value = null;
        state = const AuthSessionState(
          errorMessage: 'This entrance is for staff accounts.',
        );
        return false;
      }
      ref.read(sessionTokenProvider).value = session.token;
      state = AuthSessionState(session: session);
      return true;
    } on ApiException catch (error) {
      state = AuthSessionState(errorMessage: error.message);
      return false;
    } catch (_) {
      state = const AuthSessionState(
        errorMessage:
            'Sign-in could not be completed. Check your connection and try again.',
      );
      return false;
    }
  }

  Future<bool> register(LoginCredentials credentials) async {
    state = const AuthSessionState(isLoading: true);
    try {
      final session = await ref.read(registerAccountProvider).call(credentials);
      ref.read(sessionTokenProvider).value = session.token;
      state = AuthSessionState(session: session);
      return true;
    } on ApiException catch (error) {
      state = AuthSessionState(errorMessage: error.message);
      return false;
    } catch (_) {
      state = const AuthSessionState(
        errorMessage:
            'Registration could not be verified. Check your connection, then try signing in before registering again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await ref.read(authSessionRepositoryProvider).logout();
    ref.read(sessionTokenProvider).value = null;
    state = const AuthSessionState();
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await ref.read(authSessionRepositoryProvider).sendPasswordReset(email);
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }
}

final authSessionControllerProvider =
    NotifierProvider<AuthSessionController, AuthSessionState>(
      AuthSessionController.new,
    );

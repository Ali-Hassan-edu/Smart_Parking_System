import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/core/providers/storage_provider.dart';
import 'package:smartpark/features/authentication/data/datasources/auth_session_local_datasource.dart';
import 'package:smartpark/features/authentication/data/datasources/auth_session_remote_datasource.dart';
import 'package:smartpark/features/authentication/data/repositories/auth_session_repository_impl.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/domain/repositories/auth_session_repository.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';
import 'package:smartpark/features/authentication/domain/usecases/login.dart';
import 'package:smartpark/features/authentication/domain/usecases/register_account.dart';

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
    Future<void>.microtask(restore);
    return const AuthSessionState(isLoading: true);
  }

  Future<void> restore() async {
    final session = await ref.read(authSessionRepositoryProvider).restore();
    ref.read(sessionTokenProvider).value = session?.token;
    state = AuthSessionState(session: session);
  }

  Future<bool> login(LoginCredentials credentials) async {
    state = AuthSessionState(session: state.session, isLoading: true);
    try {
      final session = await ref.read(loginProvider).call(credentials);
      ref.read(sessionTokenProvider).value = session.token;
      state = AuthSessionState(session: session);
      return true;
    } on ApiException catch (error) {
      state = AuthSessionState(errorMessage: error.message);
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

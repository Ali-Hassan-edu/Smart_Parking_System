import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';

class AuthSessionState {
  const AuthSessionState({
    this.session,
    this.isLoading = false,
    this.errorMessage,
  });

  const AuthSessionState.initial() : this();

  final AuthSession? session;
  final bool isLoading;
  final String? errorMessage;

  bool get signedIn => session?.isCurrent ?? false;
}

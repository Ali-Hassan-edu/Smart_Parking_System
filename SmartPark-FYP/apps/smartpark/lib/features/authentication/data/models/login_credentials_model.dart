import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';

class LoginCredentialsModel {
  const LoginCredentialsModel({required this.email, required this.password});

  final String email;
  final String password;

  factory LoginCredentialsModel.fromJson(Map<String, dynamic> json) {
    return LoginCredentialsModel(
      email: Json.string(json, 'email'),
      password: Json.string(json, 'password'),
    );
  }

  Map<String, dynamic> toJson() => {'email': email, 'password': password};

  LoginCredentials toEntity() {
    return LoginCredentials(email: email, password: password);
  }
}

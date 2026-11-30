import 'package:dio/dio.dart';
import 'package:smartpark/core/network/session_token.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.token);

  final SessionToken token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final value = token.value;
    if (value == null || value.isEmpty) {
      options.headers.remove('Authorization');
    } else {
      options.headers['Authorization'] = 'Bearer $value';
    }
    handler.next(options);
  }
}

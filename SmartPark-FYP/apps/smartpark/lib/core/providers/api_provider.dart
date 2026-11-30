import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_providers.dart';
import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/core/network/auth_interceptor.dart';
import 'package:smartpark/core/network/error_interceptor.dart';
import 'package:smartpark/core/network/logging_interceptor.dart';
import 'package:smartpark/core/network/session_token.dart';

final sessionTokenProvider = Provider<SessionToken>((ref) => SessionToken());

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: config.api.baseUrl,
      connectTimeout: config.api.connectTimeout,
      receiveTimeout: config.api.receiveTimeout,
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.addAll([
    AuthInterceptor(ref.read(sessionTokenProvider)),
    LoggingInterceptor(),
    ErrorInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return ApiClient(dio);
});

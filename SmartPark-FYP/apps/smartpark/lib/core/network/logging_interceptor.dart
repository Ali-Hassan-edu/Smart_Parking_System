import 'package:dio/dio.dart';
import 'package:smartpark/core/utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  final AppLogger _logger = const AppLogger('http');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.info('${options.method} ${options.uri}');
    handler.next(options);
  }
}

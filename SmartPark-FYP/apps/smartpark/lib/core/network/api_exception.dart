import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException({required this.message, this.statusCode, this.code});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    var message = error.message ?? 'Request failed.';
    String? code;
    if (data is Map && data['error'] is Map) {
      final body = Map<Object?, Object?>.from(data['error'] as Map);
      final serverMessage = body['message'];
      final serverCode = body['code'];
      if (serverMessage is String && serverMessage.isNotEmpty) {
        message = serverMessage;
      }
      if (serverCode is String) {
        code = serverCode;
      }
    }
    return ApiException(message: message, statusCode: statusCode, code: code);
  }

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

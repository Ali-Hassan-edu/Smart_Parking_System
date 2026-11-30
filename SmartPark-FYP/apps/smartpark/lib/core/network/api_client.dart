import 'package:dio/dio.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/api_response.dart';

class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    T Function(Object? json)? parse,
  }) async {
    try {
      final response = await dio.get<Object>(path);
      return ApiResponse<T>(
        statusCode: response.statusCode ?? 0,
        data: parse == null ? null : parse(response.data),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Object?> requestData(
    String method,
    String path, {
    Object? body,
  }) async {
    try {
      final response = await dio.request<Object>(
        path,
        data: body,
        options: Options(method: method),
      );
      final raw = response.data;
      if (raw is Map && raw.containsKey('data')) {
        return raw['data'];
      }
      return raw;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}

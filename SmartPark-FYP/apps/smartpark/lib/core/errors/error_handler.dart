import 'package:smartpark/core/errors/app_exception.dart';
import 'package:smartpark/core/errors/error_messages.dart';
import 'package:smartpark/core/errors/failures.dart';
import 'package:smartpark/core/network/api_exception.dart';

abstract final class ErrorHandler {
  static Failure toFailure(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is ApiException) {
      return NetworkFailure(error.message);
    }
    if (error is AppException) {
      return ValidationFailure(error.message);
    }
    if (error is UnimplementedError) {
      return NotImplementedFailure(
        error.message ?? ErrorMessages.notImplemented,
      );
    }
    return const NotImplementedFailure(ErrorMessages.unavailable);
  }
}

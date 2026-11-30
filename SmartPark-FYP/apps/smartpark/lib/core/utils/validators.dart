import 'package:smartpark/core/constants/validation_constants.dart';

abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email is required.';
    }
    if (!_email.hasMatch(text)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < ValidationConstants.minPasswordLength) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  static String? plateNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < ValidationConstants.minPlateLength ||
        text.length > ValidationConstants.maxPlateLength) {
      return 'Enter a valid plate number.';
    }
    return null;
  }

  static String? requiredText(String? value, {required String label}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }
}

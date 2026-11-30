import 'dart:io';

String resolveDefaultApiBaseUrl() {
  if (Platform.isAndroid) {
    return 'http://10.0.2.2:5000';
  }
  return 'http://localhost:5000';
}

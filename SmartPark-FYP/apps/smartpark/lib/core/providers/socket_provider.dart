import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_providers.dart';
import 'package:smartpark/core/network/socket_service.dart';

final socketServiceProvider = Provider<SocketService>((ref) {
  final config = ref.watch(appConfigProvider);
  return SocketService(baseUrl: config.api.baseUrl);
});

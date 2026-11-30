import 'package:flutter/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrService {
  const QrService();

  Widget buildTicketCode(String payload, {double size = 200}) {
    return QrImageView(data: payload, size: size);
  }

  Future<String?> scan() {
    throw UnimplementedError(
      'Camera QR scanning is not implemented in Phase 1.',
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart' deferred as printing;

class ReceiptExport {
  const ReceiptExport();

  static const _channel = MethodChannel('smartpark/receipt_export');

  bool get canSave => kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  bool get canShare =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS => true,
        _ => false,
      };

  Future<bool> save(Uint8List bytes, String filename) async {
    if (kIsWeb) {
      // Printing's web implementation downloads the bytes as a named PDF.
      await printing.loadLibrary();
      return printing.Printing.sharePdf(bytes: bytes, filename: filename);
    }
    return await _channel.invokeMethod<bool>('savePdf', {
          'bytes': bytes,
          'filename': filename,
        }) ??
        false;
  }

  Future<bool> share(Uint8List bytes, String filename, {Rect? bounds}) async {
    await printing.loadLibrary();
    return printing.Printing.sharePdf(
      bytes: bytes,
      filename: filename,
      bounds: bounds,
      subject: 'SmartPark parking receipt',
    );
  }
}

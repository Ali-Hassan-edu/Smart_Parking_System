export 'package:smartpark/core/network/api_base_url_stub.dart'
    if (dart.library.html) 'package:smartpark/core/network/api_base_url_web.dart'
    if (dart.library.io) 'package:smartpark/core/network/api_base_url_io.dart';

import 'package:uuid/uuid.dart';

abstract final class UuidUtils {
  static const Uuid _uuid = Uuid();

  static String eventId() => _uuid.v4();
}

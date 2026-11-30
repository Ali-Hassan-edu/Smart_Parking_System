import 'package:smartpark/core/enums/connection_status.dart';
import 'package:smartpark/core/network/network_info.dart';

class ConnectivityService {
  const ConnectivityService(this.networkInfo);

  final NetworkInfo networkInfo;

  Future<ConnectionStatus> current() async {
    final online = await networkInfo.isOnline;
    return online ? ConnectionStatus.online : ConnectionStatus.offline;
  }
}

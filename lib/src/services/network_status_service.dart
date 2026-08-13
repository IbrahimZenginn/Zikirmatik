import 'dart:async';
import 'dart:io';

abstract interface class NetworkStatusService {
  Future<bool> hasInternetAccess();
}

class SilentNetworkStatusService implements NetworkStatusService {
  const SilentNetworkStatusService({this.timeout = const Duration(seconds: 2)});

  final Duration timeout;

  @override
  Future<bool> hasInternetAccess() async {
    try {
      final addresses = await InternetAddress.lookup(
        'google.com',
      ).timeout(timeout);
      return addresses.any((address) => address.rawAddress.isNotEmpty);
    } on Object {
      return false;
    }
  }
}

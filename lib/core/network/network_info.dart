// lib/core/network/network_info.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:internet_connection_checker/internet_connection_checker.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final InternetConnectionChecker? connectionChecker;

  NetworkInfoImpl([this.connectionChecker]);

  @override
  Future<bool> get isConnected async {
    // For web, assume always connected
    if (kIsWeb) {
      return true;
    }

    // For mobile, use InternetConnectionChecker
    if (connectionChecker != null) {
      return connectionChecker!.hasConnection;
    }

    // Fallback - assume connected if no checker available
    return true;
  }
}

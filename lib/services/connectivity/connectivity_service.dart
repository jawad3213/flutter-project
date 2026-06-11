import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService(this._connectivity);

  final Connectivity _connectivity;

  Stream<List<ConnectivityResult>> watchConnectivity() {
    return _connectivity.onConnectivityChanged;
  }

  Future<bool> isOnline() async {
    final List<ConnectivityResult> result = await _connectivity
        .checkConnectivity();
    return result.any(
      (ConnectivityResult item) => item != ConnectivityResult.none,
    );
  }
}

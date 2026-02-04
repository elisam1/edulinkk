import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';

/// Service to monitor network connectivity
///
/// This service provides real-time network status updates
/// and helps implement offline-first functionality.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final Logger _logger = Logger();

  StreamController<bool>? _connectivityStreamController;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  /// Stream of connectivity status (true = connected, false = disconnected)
  Stream<bool> get connectivityStream {
    _connectivityStreamController ??= StreamController<bool>.broadcast();
    return _connectivityStreamController!.stream;
  }

  /// Check if device currently has internet connection
  Future<bool> get isConnected async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _isConnectedFromResults(results);
    } catch (e) {
      _logger.e('Error checking connectivity: $e');
      return false;
    }
  }

  /// Start monitoring connectivity changes
  void startMonitoring() {
    _logger.i('Starting connectivity monitoring');

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final connected = _isConnectedFromResults(results);
        _logger.i('Connectivity changed: ${connected ? 'Online' : 'Offline'}');
        _connectivityStreamController?.add(connected);
      },
      onError: (error) {
        _logger.e('Connectivity monitoring error: $error');
        _connectivityStreamController?.add(false);
      },
    );
  }

  /// Stop monitoring connectivity changes
  void stopMonitoring() {
    _logger.i('Stopping connectivity monitoring');
    _connectivitySubscription?.cancel();
    _connectivityStreamController?.close();
  }

  /// Helper to determine if connectivity results mean connected
  bool _isConnectedFromResults(List<ConnectivityResult> results) {
    // If any result is not 'none', we have connectivity
    return results.any((result) => result != ConnectivityResult.none);
  }

  /// Dispose resources
  void dispose() {
    stopMonitoring();
  }
}

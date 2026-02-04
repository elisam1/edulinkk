import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';

/// Service to monitor network connectivity
class ConnectivityService {
  static final Logger _logger = Logger();
  static final Connectivity _connectivity = Connectivity();

  static bool _isOnline = true;
  static StreamSubscription<List<ConnectivityResult>>? _subscription;
  static final _onlineController = StreamController<bool>.broadcast();

  /// Stream of online/offline status changes
  static Stream<bool> get onlineStream => _onlineController.stream;

  /// Current online status
  static bool get isOnline => _isOnline;

  /// Initialize connectivity monitoring
  static Future<void> initialize() async {
    try {
      // Check initial status
      final results = await _connectivity.checkConnectivity();
      _isOnline = _hasConnection(results);
      _logger.i('Initial connectivity: ${_isOnline ? "online" : "offline"}');

      // Listen for changes
      _subscription = _connectivity.onConnectivityChanged.listen((results) {
        final wasOnline = _isOnline;
        _isOnline = _hasConnection(results);

        if (wasOnline != _isOnline) {
          _logger
              .i('Connectivity changed: ${_isOnline ? "online" : "offline"}');
          _onlineController.add(_isOnline);
        }
      });
    } catch (e) {
      _logger.e('Failed to initialize connectivity service', error: e);
      // Assume online if we can't check
      _isOnline = true;
    }
  }

  static bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) =>
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet);
  }

  /// Clean up resources
  static void dispose() {
    _subscription?.cancel();
    _onlineController.close();
  }
}

import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Centralized service for accurate internet and connectivity monitoring
class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool _isOnline = true; // Default optimistic to avoid false offline on load
  Timer? _pollingTimer;
  bool _initialized = false;

  bool get isOnline => _isOnline;
  Stream<bool> get onConnectivityChanged => _controller.stream;

  /// Initialize listeners and perform an initial connectivity check
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Perform immediate check
    await checkConnection();

    // Listen to system connectivity stream
    _connectivity.onConnectivityChanged.listen((_) {
      checkConnection();
    });

    // Periodic check every 15 seconds to detect real connection changes
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      checkConnection();
    });
  }

  /// Verifies true internet access via adapter check and DNS lookup
  Future<bool> checkConnection() async {
    bool hasConnection = false;

    try {
      final results = await _connectivity.checkConnectivity();
      final hasValidAdapter = results.any((r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn ||
          r == ConnectivityResult.other);

      if (kIsWeb) {
        hasConnection = hasValidAdapter || !results.contains(ConnectivityResult.none);
      } else {
        // Real DNS lookup check to verify internet reachability
        try {
          final lookup = await InternetAddress.lookup('dns.google')
              .timeout(const Duration(seconds: 2));
          hasConnection = lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
        } catch (_) {
          try {
            final fallback = await InternetAddress.lookup('google.com')
                .timeout(const Duration(seconds: 2));
            hasConnection = fallback.isNotEmpty && fallback[0].rawAddress.isNotEmpty;
          } catch (_) {
            // If DNS lookup failed, fall back to adapter status
            hasConnection = hasValidAdapter && !results.contains(ConnectivityResult.none);
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Network check error: $e');
      hasConnection = true; // Optimistic fallback
    }

    if (_isOnline != hasConnection) {
      _isOnline = hasConnection;
      _controller.add(_isOnline);
    }

    return _isOnline;
  }

  void dispose() {
    _pollingTimer?.cancel();
    _controller.close();
  }
}


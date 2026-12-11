import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/network_service.dart';
import '../../../../core/theme/text_styles.dart';

class ConnectionStatusIndicator extends StatefulWidget {
  const ConnectionStatusIndicator({super.key});

  @override
  State<ConnectionStatusIndicator> createState() =>
      _ConnectionStatusIndicatorState();
}

class _ConnectionStatusIndicatorState extends State<ConnectionStatusIndicator> {
  final NetworkService _networkService = NetworkService();
  late bool _isOnline;
  StreamSubscription<bool>? _subscription;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _isOnline = _networkService.isOnline;

    // Trigger immediate connection check
    _checkStatus();

    // Listen to real-time connectivity changes
    _subscription = _networkService.onConnectivityChanged.listen((status) {
      if (mounted && _isOnline != status) {
        setState(() => _isOnline = status);
      }
    });
  }

  Future<void> _checkStatus() async {
    if (_isChecking) return;
    _isChecking = true;
    final status = await _networkService.checkConnection();
    if (mounted) {
      setState(() {
        _isOnline = status;
        _isChecking = false;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connected = _isOnline;
    final label = connected ? "Online" : "Offline";
    final color = connected ? AppColors.success : Colors.red;
    final glow = connected ? 1.0 : 0.0;

    return Tooltip(
      message: connected
          ? "Connected to internet (Click to re-check)"
          : "Offline mode (Click to retry connection)",
      child: InkWell(
        onTap: _checkStatus,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.5 * glow),
                      blurRadius: 4 * glow,
                      spreadRadius: 2 * glow,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: ResponsiveHelper.getResponsiveTextStyle(
                  context,
                  AppStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: connected ? AppColors.textPrimary : Colors.red,
                  ),
                ),
              ),
              if (_isChecking) ...[
                const SizedBox(width: 6),
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

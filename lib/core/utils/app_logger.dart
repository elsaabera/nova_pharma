import 'package:logger/logger.dart';

/// Global application logger
///
/// Usage:
/// ```dart
/// AppLogger.info('Product loaded', data: product);
/// AppLogger.error('Failed to sync', error: e, stackTrace: st);
/// AppLogger.debug('Debug info');
/// ```
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug, // Change to Level.info for production
  );

  static void debug(String message, {dynamic data}) {
    _logger.d(message, error: data);
  }

  static void info(String message, {dynamic data}) {
    _logger.i(message, error: data);
  }

  static void warning(String message, {dynamic data}) {
    _logger.w(message, error: data);
  }

  static void error(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  static void fatal(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// For verbose logging (only in debug mode)
  static void verbose(String message, {dynamic data}) {
    _logger.t(message, error: data);
  }

  /// Log connectivity changes
  static void connectivity(String status) {
    _logger.i('🌐 Connectivity: $status');
  }

  /// Log sync operations
  static void sync(String message, {bool success = true}) {
    if (success) {
      _logger.i('✅ Sync: $message');
    } else {
      _logger.e('❌ Sync Failed: $message');
    }
  }

  /// Log user actions
  static void userAction(String action, {dynamic data}) {
    _logger.i('👤 User Action: $action', error: data);
  }

  /// Log database operations
  static void database(String operation, {dynamic data}) {
    _logger.d('💾 Database: $operation', error: data);
  }
}

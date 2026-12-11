import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/audit_log_model.dart';
import '../utils/app_logger.dart';

/// Service for writing audit log entries to Firestore
class AuditService {
  AuditService._();
  static final AuditService _instance = AuditService._();
  static AuditService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'audit_logs';

  /// Log an action
  static Future<void> log({
    required AuditAction action,
    required AuditResource resource,
    required String resourceId,
    String? resourceName,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
    bool success = true,
    String? errorMessage,
    String? overrideUserId,
    String? overrideUserEmail,
    String? overrideUserRole,
  }) async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final userId = overrideUserId ?? firebaseUser?.uid ?? 'unknown';
      final userEmail = overrideUserEmail ?? firebaseUser?.email ?? 'unknown';

      final log = AuditLogModel(
        id: const Uuid().v4(),
        userId: userId,
        userEmail: userEmail,
        userRole: overrideUserRole ?? 'unknown',
        action: action,
        resource: resource,
        resourceId: resourceId,
        resourceName: resourceName,
        before: before,
        after: after,
        success: success,
        errorMessage: errorMessage,
        timestamp: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(log.id)
          .set(log.toJson());

      AppLogger.info('📋 Audit: ${log.summary}');
    } catch (e) {
      // Audit logging should never block the main operation
      AppLogger.warning('⚠️ Failed to write audit log: $e');
    }
  }

  /// Fetch audit logs with optional filters
  Future<List<AuditLogModel>> fetchLogs({
    int limit = 100,
    AuditResource? resource,
    AuditAction? action,
    String? userId,
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(_collection)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (resource != null) {
        query = query.where('resource', isEqualTo: resource.name);
      }
      if (action != null) {
        query = query.where('action', isEqualTo: action.name);
      }
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }
      if (from != null) {
        query = query.where(
          'timestamp',
          isGreaterThanOrEqualTo: from.toIso8601String(),
        );
      }
      if (to != null) {
        query = query.where(
          'timestamp',
          isLessThanOrEqualTo: to.toIso8601String(),
        );
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return AuditLogModel.fromJson(data);
      }).toList();
    } catch (e, st) {
      AppLogger.error('Failed to fetch audit logs', error: e, stackTrace: st);
      return [];
    }
  }
}

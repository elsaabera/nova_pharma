import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';

/// Data source for aggregating analytics data from Firestore
class AnalyticsDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Sales Analytics ──────────────────────────────────────────────────────

  /// Fetch all invoices within a date range
  Future<List<Map<String, dynamic>>> fetchInvoicesInRange(
    DateTime from,
    DateTime to,
  ) async {
    try {
      AppLogger.database('Fetching invoices from $from to $to');
      final snapshot = await _firestore
          .collection('invoices')
          .where('date', isGreaterThanOrEqualTo: from.toIso8601String())
          .where('date', isLessThanOrEqualTo: to.toIso8601String())
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching invoices for analytics',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  /// Fetch all invoices (for full history analytics)
  Future<List<Map<String, dynamic>>> fetchAllInvoices() async {
    try {
      AppLogger.database('Fetching all invoices for analytics');
      final snapshot = await _firestore.collection('invoices').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error('Error fetching all invoices', error: e, stackTrace: st);
      return [];
    }
  }

  // ── Product Analytics ─────────────────────────────────────────────────────

  /// Fetch all products for inventory value analysis
  Future<List<Map<String, dynamic>>> fetchAllProducts() async {
    try {
      AppLogger.database('Fetching all products for analytics');
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['barcode'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching products for analytics',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  // ── Returns Analytics ────────────────────────────────────────────────────

  /// Fetch all returns for return rate analysis
  Future<List<Map<String, dynamic>>> fetchAllReturns() async {
    try {
      AppLogger.database('Fetching all returns for analytics');
      final snapshot = await _firestore.collection('returns').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching returns for analytics',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  // ── User Analytics ────────────────────────────────────────────────────────

  /// Fetch all users for customer analytics
  Future<List<Map<String, dynamic>>> fetchAllUsers() async {
    try {
      AppLogger.database('Fetching all users for analytics');
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching users for analytics',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  // ── Batch Analytics ───────────────────────────────────────────────────────

  /// Fetch all batches for expiry analytics
  Future<List<Map<String, dynamic>>> fetchAllBatches() async {
    try {
      AppLogger.database('Fetching all batches for analytics');
      final snapshot = await _firestore.collection('batches').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching batches for analytics',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }
}

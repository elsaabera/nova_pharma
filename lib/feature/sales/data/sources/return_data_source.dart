import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/return_model.dart';

/// Data source for managing returns and refunds
class ReturnDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'returns';

  /// Fetch all returns
  Future<List<ReturnModel>> fetchReturns() async {
    try {
      AppLogger.database('Fetching all returns');

      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('returnDate', descending: true)
          .get();

      final returns = snapshot.docs
          .map((doc) => ReturnModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      AppLogger.database('Fetched ${returns.length} returns');
      return returns;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch returns',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch returns by invoice ID
  Future<List<ReturnModel>> fetchReturnsByInvoice(String invoiceId) async {
    try {
      AppLogger.database('Fetching returns for invoice: $invoiceId');
      final snapshot = await _firestore
          .collection(_collection)
          .where('invoiceId', isEqualTo: invoiceId)
          .get();
      final returns =
          snapshot.docs
              .map((doc) => ReturnModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList()
            ..sort((a, b) => b.returnDate.compareTo(a.returnDate));
      AppLogger.database(
        'Found ${returns.length} returns for invoice $invoiceId',
      );
      return returns;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch returns for invoice',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch returns by status
  Future<List<ReturnModel>> fetchReturnsByStatus(ReturnStatus status) async {
    try {
      AppLogger.database('Fetching returns with status: ${status.name}');
      final snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: status.name)
          .get();
      final returns =
          snapshot.docs
              .map((doc) => ReturnModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList()
            ..sort((a, b) => b.returnDate.compareTo(a.returnDate));
      AppLogger.database('Found ${returns.length} ${status.name} returns');
      return returns;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch returns by status',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch returns by customer ID
  Future<List<ReturnModel>> fetchReturnsByCustomer(String customerId) async {
    try {
      AppLogger.database('Fetching returns for customer: $customerId');
      final snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .get();
      final returns =
          snapshot.docs
              .map((doc) => ReturnModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList()
            ..sort((a, b) => b.returnDate.compareTo(a.returnDate));
      AppLogger.database('Found ${returns.length} returns for customer');
      return returns;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch returns for customer',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch returns by date range
  Future<List<ReturnModel>> fetchReturnsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      AppLogger.database('Fetching returns between $startDate and $endDate');
      final snapshot = await _firestore.collection(_collection).get();
      final returns =
          snapshot.docs
              .map((doc) => ReturnModel.fromJson({...doc.data(), 'id': doc.id}))
              .where(
                (r) =>
                    r.returnDate.isAfter(
                      startDate.subtract(const Duration(days: 1)),
                    ) &&
                    r.returnDate.isBefore(endDate.add(const Duration(days: 1))),
              )
              .toList()
            ..sort((a, b) => b.returnDate.compareTo(a.returnDate));
      AppLogger.database('Found ${returns.length} returns in date range');
      return returns;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch returns by date range',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Add a new return
  Future<void> addReturn(ReturnModel returnModel) async {
    try {
      AppLogger.database('Adding new return: ${returnModel.id}');

      await _firestore
          .collection(_collection)
          .doc(returnModel.id)
          .set(returnModel.toJson());

      AppLogger.database('Return added successfully: ${returnModel.id}');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to add return', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Update an existing return
  Future<void> updateReturn(ReturnModel returnModel) async {
    try {
      AppLogger.database('Updating return: ${returnModel.id}');

      await _firestore
          .collection(_collection)
          .doc(returnModel.id)
          .update(returnModel.toJson());

      AppLogger.database('Return updated successfully: ${returnModel.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to update return',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Approve a return
  Future<void> approveReturn(
    String returnId,
    String processedBy, {
    String? refundReference,
    RefundMethod? refundMethod,
  }) async {
    try {
      AppLogger.database('Approving return: $returnId');

      final updates = {
        'status': ReturnStatus.approved.name,
        'processedBy': processedBy,
        'processedDate': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (refundReference != null) {
        updates['refundReference'] = refundReference;
      }

      if (refundMethod != null) {
        updates['refundMethod'] = refundMethod.name;
      }

      await _firestore.collection(_collection).doc(returnId).update(updates);

      AppLogger.database('Return approved: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to approve return',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Reject a return
  Future<void> rejectReturn(
    String returnId,
    String processedBy,
    String reason,
  ) async {
    try {
      AppLogger.database('Rejecting return: $returnId');

      await _firestore.collection(_collection).doc(returnId).update({
        'status': ReturnStatus.rejected.name,
        'processedBy': processedBy,
        'processedDate': DateTime.now().toIso8601String(),
        'notes': reason,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      AppLogger.database('Return rejected: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to reject return',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Complete a return (mark as completed after refund is issued)
  Future<void> completeReturn(String returnId) async {
    try {
      AppLogger.database('Completing return: $returnId');

      await _firestore.collection(_collection).doc(returnId).update({
        'status': ReturnStatus.completed.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      AppLogger.database('Return completed: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to complete return',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Delete a return (admin only, for testing or error correction)
  Future<void> deleteReturn(String returnId) async {
    try {
      AppLogger.database('Deleting return: $returnId');

      await _firestore.collection(_collection).doc(returnId).delete();

      AppLogger.database('Return deleted: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to delete return',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get return statistics
  Future<Map<String, int>> getReturnStatistics() async {
    try {
      AppLogger.database('Fetching return statistics');

      final snapshot = await _firestore.collection(_collection).get();

      final stats = {
        'total': snapshot.docs.length,
        'pending': 0,
        'approved': 0,
        'rejected': 0,
        'completed': 0,
      };

      for (final doc in snapshot.docs) {
        final status = doc.data()['status'] as String?;
        if (status != null) {
          stats[status] = (stats[status] ?? 0) + 1;
        }
      }

      AppLogger.database('Return statistics: $stats');
      return stats;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch return statistics',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

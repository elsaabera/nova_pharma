import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/prescription_model.dart';

/// Data source for prescription management in Firestore
class PrescriptionDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'prescriptions';

  // Typed collection reference - avoids cast issues with doc.data()
  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(_collection);

  /// Fetch all prescriptions (for pharmacist review)
  Future<List<PrescriptionModel>> fetchPrescriptions({
    PrescriptionStatus? status,
  }) async {
    try {
      AppLogger.database('Fetching prescriptions');

      Query<Map<String, dynamic>> query = _col;

      if (status != null) {
        query = _col.where('status', isEqualTo: status.name);
      }

      final snapshot = await query.get();
      AppLogger.database('Fetched ${snapshot.docs.length} prescriptions');

      final results = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return PrescriptionModel.fromJson(data);
      }).toList();

      // Sort in memory - avoids composite index requirement
      results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return results;
    } catch (e, st) {
      AppLogger.error('Error fetching prescriptions', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch prescriptions for a specific customer
  Future<List<PrescriptionModel>> fetchPrescriptionsByCustomer(
    String customerId,
  ) async {
    try {
      AppLogger.database('Fetching prescriptions for customer: $customerId');
      // Note: orderBy removed to avoid requiring a composite index
      final snapshot = await _col
          .where('customerId', isEqualTo: customerId)
          .get();

      final results = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return PrescriptionModel.fromJson(data);
      }).toList();

      // Sort in memory instead
      results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return results;
    } catch (e, st) {
      AppLogger.error(
        'Error fetching customer prescriptions',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch approved prescriptions for a product barcode
  Future<List<PrescriptionModel>> fetchApprovedForProduct(
    String barcode,
    String customerId,
  ) async {
    try {
      AppLogger.database('Checking prescriptions for $barcode / $customerId');
      final snapshot = await _col
          .where('customerId', isEqualTo: customerId)
          .where('status', isEqualTo: 'approved')
          .get();

      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return PrescriptionModel.fromJson(data);
          })
          .where((p) {
            final notExpired =
                p.expiryDate == null || p.expiryDate!.isAfter(DateTime.now());
            return p.productBarcodes.contains(barcode) && notExpired;
          })
          .toList();
    } catch (e, st) {
      AppLogger.error(
        'Error checking prescription for product',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Add a new prescription
  Future<void> addPrescription(PrescriptionModel prescription) async {
    try {
      AppLogger.database('Adding prescription: ${prescription.id}');
      await _col.doc(prescription.id).set(prescription.toJson());
      AppLogger.info('✅ Prescription added: ${prescription.id}');
    } catch (e, st) {
      AppLogger.error('Error adding prescription', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Approve a prescription
  Future<void> approvePrescription(
    String id,
    String approvedBy,
    String approvedByName,
  ) async {
    try {
      AppLogger.database('Approving prescription: $id');
      await _col.doc(id).update({
        'status': PrescriptionStatus.approved.name,
        'approvedBy': approvedBy,
        'approvedByName': approvedByName,
        'approvalDate': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      AppLogger.info('✅ Prescription approved: $id');
    } catch (e, st) {
      AppLogger.error('Error approving prescription', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Reject a prescription
  Future<void> rejectPrescription(
    String id,
    String rejectedBy,
    String reason,
  ) async {
    try {
      AppLogger.database('Rejecting prescription: $id');
      await _col.doc(id).update({
        'status': PrescriptionStatus.rejected.name,
        'approvedBy': rejectedBy,
        'rejectionReason': reason,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      AppLogger.info('✅ Prescription rejected: $id');
    } catch (e, st) {
      AppLogger.error('Error rejecting prescription', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete a prescription
  Future<void> deletePrescription(String id) async {
    try {
      AppLogger.database('Deleting prescription: $id');
      await _col.doc(id).delete();
      AppLogger.info('✅ Prescription deleted: $id');
    } catch (e, st) {
      AppLogger.error('Error deleting prescription', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get pending count for notification badge
  Future<int> getPendingCount() async {
    try {
      final snapshot = await _col
          .where('status', isEqualTo: 'pending')
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      AppLogger.warning('Could not get pending prescription count: $e');
      return 0;
    }
  }
}

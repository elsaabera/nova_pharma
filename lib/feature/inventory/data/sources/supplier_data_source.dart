import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/branch_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/supplier_model.dart';

/// Data source for supplier CRUD operations in Firestore
class SupplierDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'suppliers';
  final BranchService _branchService = BranchService();

  /// Fetch all suppliers - filtered by current branch if set
  Future<List<Map<String, dynamic>>> fetchSuppliers({String? branchId}) async {
    try {
      AppLogger.database('Fetching suppliers from Firestore');

      final filterBranchId = branchId ?? _branchService.currentBranchId;
      Query query = _firestore.collection(_collection);

      if (filterBranchId != null) {
        AppLogger.database('Filtering suppliers by branchId: $filterBranchId');
        query = query.where('branchId', isEqualTo: filterBranchId);
      }

      final snapshot = await query.get();
      AppLogger.database('Fetched ${snapshot.docs.length} suppliers');

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error('Error fetching suppliers', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch single supplier by ID
  Future<Map<String, dynamic>?> fetchSupplierById(String id) async {
    try {
      AppLogger.database('Fetching supplier: $id');
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) {
        AppLogger.warning('Supplier not found: $id');
        return null;
      }

      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    } catch (e, st) {
      AppLogger.error('Error fetching supplier $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Add new supplier
  Future<void> addSupplier(SupplierModel supplier) async {
    try {
      AppLogger.database('Adding supplier: ${supplier.name}');
      await _firestore
          .collection(_collection)
          .doc(supplier.id)
          .set(supplier.toJson());
      AppLogger.info('✅ Supplier added: ${supplier.name}');
    } catch (e, st) {
      AppLogger.error('Error adding supplier', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update existing supplier
  Future<void> updateSupplier(String id, Map<String, dynamic> data) async {
    try {
      AppLogger.database('Updating supplier: $id');
      await _firestore.collection(_collection).doc(id).update(data);
      AppLogger.info('✅ Supplier updated: $id');
    } catch (e, st) {
      AppLogger.error('Error updating supplier $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete supplier
  Future<void> deleteSupplier(String id) async {
    try {
      AppLogger.database('Deleting supplier: $id');
      await _firestore.collection(_collection).doc(id).delete();
      AppLogger.info('✅ Supplier deleted: $id');
    } catch (e, st) {
      AppLogger.error('Error deleting supplier $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Toggle supplier active status
  Future<void> toggleSupplierStatus(String id, bool isActive) async {
    try {
      AppLogger.database('Toggling supplier status: $id -> $isActive');
      await _firestore.collection(_collection).doc(id).update({
        'isActive': isActive,
      });
      AppLogger.info('✅ Supplier status updated: $id');
    } catch (e, st) {
      AppLogger.error(
        'Error toggling supplier status',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Search suppliers by name or email
  Future<List<Map<String, dynamic>>> searchSuppliers(String query) async {
    try {
      AppLogger.database('Searching suppliers: $query');
      final allSuppliers = await fetchSuppliers();

      final results = allSuppliers.where((supplier) {
        final name = (supplier['name'] as String? ?? '').toLowerCase();
        final email = (supplier['email'] as String? ?? '').toLowerCase();
        final searchQuery = query.toLowerCase();

        return name.contains(searchQuery) || email.contains(searchQuery);
      }).toList();

      AppLogger.database('Found ${results.length} suppliers');
      return results;
    } catch (e, st) {
      AppLogger.error('Error searching suppliers', error: e, stackTrace: st);
      rethrow;
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/branch_model.dart';

/// Data source for branch management in Firestore
class BranchDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'branches';

  /// Fetch all branches
  Future<List<BranchModel>> fetchBranches({bool activeOnly = false}) async {
    try {
      AppLogger.database('Fetching branches from Firestore');
      Query query = _firestore.collection(_collection);

      if (activeOnly) {
        query = query.where('isActive', isEqualTo: true);
      }

      final snapshot = await query.get();
      AppLogger.database('Fetched ${snapshot.docs.length} branches');

      return snapshot.docs
          .map(
            (doc) => BranchModel.fromJson({
              ...(doc.data() as Map<String, dynamic>),
              'id': doc.id,
            }),
          )
          .toList();
    } catch (e, st) {
      AppLogger.error('Error fetching branches', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch a single branch by ID
  Future<BranchModel?> fetchBranchById(String id) async {
    try {
      AppLogger.database('Fetching branch: $id');
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) {
        AppLogger.warning('Branch not found: $id');
        return null;
      }

      return BranchModel.fromJson({
        ...(doc.data() as Map<String, dynamic>),
        'id': doc.id,
      });
    } catch (e, st) {
      AppLogger.error('Error fetching branch $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Add a new branch
  Future<void> addBranch(BranchModel branch) async {
    try {
      AppLogger.database('Adding branch: ${branch.name}');
      await _firestore
          .collection(_collection)
          .doc(branch.id)
          .set(branch.toJson());
      AppLogger.info('✅ Branch added: ${branch.name}');
    } catch (e, st) {
      AppLogger.error('Error adding branch', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update an existing branch
  Future<void> updateBranch(String id, Map<String, dynamic> data) async {
    try {
      AppLogger.database('Updating branch: $id');
      data['updatedAt'] = DateTime.now().toIso8601String();
      await _firestore.collection(_collection).doc(id).update(data);
      AppLogger.info('✅ Branch updated: $id');
    } catch (e, st) {
      AppLogger.error('Error updating branch $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete a branch
  Future<void> deleteBranch(String id) async {
    try {
      AppLogger.database('Deleting branch: $id');
      await _firestore.collection(_collection).doc(id).delete();
      AppLogger.info('✅ Branch deleted: $id');
    } catch (e, st) {
      AppLogger.error('Error deleting branch $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Toggle branch active status
  Future<void> toggleBranchStatus(String id, bool isActive) async {
    try {
      await updateBranch(id, {'isActive': isActive});
      AppLogger.info(
        '✅ Branch $id status toggled to ${isActive ? "Active" : "Inactive"}',
      );
    } catch (e, st) {
      AppLogger.error('Error toggling branch status', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get branches managed by a specific user
  Future<List<BranchModel>> fetchBranchesByManager(String managerId) async {
    try {
      AppLogger.database('Fetching branches for manager: $managerId');
      final snapshot = await _firestore
          .collection(_collection)
          .where('managerId', isEqualTo: managerId)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map(
            (doc) => BranchModel.fromJson({
              ...(doc.data() as Map<String, dynamic>),
              'id': doc.id,
            }),
          )
          .toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching branches for manager',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }
}

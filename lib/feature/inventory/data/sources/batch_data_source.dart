import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/branch_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/batch_model.dart';

/// Data source for batch/lot tracking in Firestore
class BatchDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'batches';
  final BranchService _branchService = BranchService();

  /// Fetch all batches - filtered by current branch if set
  Future<List<Map<String, dynamic>>> fetchBatches({String? branchId}) async {
    try {
      AppLogger.database('Fetching batches from Firestore');

      final filterBranchId = branchId ?? _branchService.currentBranchId;

      Query query = _firestore.collection(_collection);

      if (filterBranchId != null) {
        AppLogger.database('Filtering batches by branchId: $filterBranchId');
        query = _firestore
            .collection(_collection)
            .where('branchId', isEqualTo: filterBranchId);
      }

      final snapshot = await query.get();
      AppLogger.database('Fetched ${snapshot.docs.length} batches');

      final results = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      // Sort by expiryDate ascending in memory
      results.sort((a, b) {
        final aExp = a['expiryDate']?.toString() ?? '';
        final bExp = b['expiryDate']?.toString() ?? '';
        return aExp.compareTo(bExp);
      });

      return results;
    } catch (e, st) {
      AppLogger.error('Error fetching batches', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch batches for specific product
  Future<List<Map<String, dynamic>>> fetchBatchesByProduct(
    String barcode,
  ) async {
    try {
      AppLogger.database('Fetching batches for product: $barcode');
      final query = await _firestore
          .collection(_collection)
          .where('productBarcode', isEqualTo: barcode)
          .where('isActive', isEqualTo: true)
          .get();

      AppLogger.database('Found ${query.docs.length} batches for $barcode');

      final results = query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Sort in memory to avoid composite index requirement
      results.sort((a, b) {
        final aExp = a['expiryDate']?.toString() ?? '';
        final bExp = b['expiryDate']?.toString() ?? '';
        return aExp.compareTo(bExp);
      });
      return results;
    } catch (e, st) {
      AppLogger.error(
        'Error fetching batches for product',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch expired batches (filtered in memory to avoid multi-inequality index requirements)
  Future<List<Map<String, dynamic>>> fetchExpiredBatches() async {
    try {
      AppLogger.database('Fetching expired batches');
      final now = DateTime.now();

      final query = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      final expired = query.docs
          .where((doc) {
            final data = doc.data();
            final qty = (data['quantity'] as num?)?.toInt() ?? 0;
            if (qty <= 0) return false;
            final expiry = data['expiryDate'];
            if (expiry is Timestamp) {
              return expiry.toDate().isBefore(now);
            }
            return false;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();

      AppLogger.warning('Found ${expired.length} expired batches');
      return expired;
    } catch (e, st) {
      AppLogger.error(
        'Error fetching expired batches',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch near-expiry batches (expiring within specified days)
  Future<List<Map<String, dynamic>>> fetchNearExpiryBatches({
    int days = 30,
  }) async {
    try {
      AppLogger.database('Fetching batches expiring within $days days');
      final now = DateTime.now();
      final futureDate = now.add(Duration(days: days));

      final query = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      final nearExpiry = query.docs
          .where((doc) {
            final data = doc.data();
            final qty = (data['quantity'] as num?)?.toInt() ?? 0;
            if (qty <= 0) return false;
            final expiry = data['expiryDate'];
            if (expiry is Timestamp) {
              final expiryDt = expiry.toDate();
              return expiryDt.isAfter(now) &&
                  (expiryDt.isBefore(futureDate) ||
                      expiryDt.isAtSameMomentAs(futureDate));
            }
            return false;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();

      AppLogger.warning(
        'Found ${nearExpiry.length} batches expiring within $days days',
      );

      return nearExpiry;
    } catch (e, st) {
      AppLogger.error(
        'Error fetching near-expiry batches',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch single batch by ID
  Future<Map<String, dynamic>?> fetchBatchById(String id) async {
    try {
      AppLogger.database('Fetching batch: $id');
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) {
        AppLogger.warning('Batch not found: $id');
        return null;
      }

      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    } catch (e, st) {
      AppLogger.error('Error fetching batch $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Add new batch - auto-tags with current branch
  Future<void> addBatch(BatchModel batch) async {
    try {
      AppLogger.database('Adding batch: ${batch.batchNumber}');
      final json = batch.toJson();
      // Auto-tag with branch if not set
      final branchId = _branchService.currentBranchId;
      if (branchId != null && json['branchId'] == null) {
        json['branchId'] = branchId;
      }
      await _firestore.collection(_collection).doc(batch.id).set(json);
      AppLogger.info('✅ Batch added: ${batch.batchNumber}');
    } catch (e, st) {
      AppLogger.error('Error adding batch', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update existing batch
  Future<void> updateBatch(String id, Map<String, dynamic> data) async {
    try {
      AppLogger.database('Updating batch: $id');
      await _firestore.collection(_collection).doc(id).update(data);
      AppLogger.info('✅ Batch updated: $id');
    } catch (e, st) {
      AppLogger.error('Error updating batch $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update batch quantity (after sale or stock adjustment)
  Future<void> updateBatchQuantity(String id, int quantityChange) async {
    try {
      AppLogger.database('Updating batch quantity: $id by $quantityChange');

      final batch = await fetchBatchById(id);
      if (batch == null) {
        throw Exception('Batch not found: $id');
      }

      final currentQty = batch['quantity'] as int;
      final newQty = currentQty + quantityChange;

      if (newQty < 0) {
        throw Exception('Insufficient batch quantity');
      }

      await updateBatch(id, {'quantity': newQty});
      AppLogger.info('✅ Batch quantity updated: $id -> $newQty');
    } catch (e, st) {
      AppLogger.error(
        'Error updating batch quantity',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Deactivate batch (mark as inactive)
  Future<void> deactivateBatch(String id) async {
    try {
      AppLogger.database('Deactivating batch: $id');
      await _firestore.collection(_collection).doc(id).update({
        'isActive': false,
      });
      AppLogger.info('✅ Batch deactivated: $id');
    } catch (e, st) {
      AppLogger.error('Error deactivating batch', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get batch summary by product (total quantity, expiry status)
  Future<Map<String, dynamic>> getBatchSummaryByProduct(String barcode) async {
    try {
      AppLogger.database('Getting batch summary for: $barcode');
      final batches = await fetchBatchesByProduct(barcode);

      int totalQuantity = 0;
      int expiredQuantity = 0;
      int nearExpiryQuantity = 0;
      final now = DateTime.now();
      final nearExpiryDate = now.add(const Duration(days: 30));

      for (var batchData in batches) {
        final qty = batchData['quantity'] as int;
        totalQuantity += qty;

        final expiryDate = (batchData['expiryDate'] as Timestamp).toDate();

        if (expiryDate.isBefore(now)) {
          expiredQuantity += qty;
        } else if (expiryDate.isBefore(nearExpiryDate)) {
          nearExpiryQuantity += qty;
        }
      }

      return {
        'productBarcode': barcode,
        'totalBatches': batches.length,
        'totalQuantity': totalQuantity,
        'expiredQuantity': expiredQuantity,
        'nearExpiryQuantity': nearExpiryQuantity,
        'goodQuantity': totalQuantity - expiredQuantity - nearExpiryQuantity,
      };
    } catch (e, st) {
      AppLogger.error('Error getting batch summary', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Get oldest batch for FIFO (First In, First Out) inventory management
  Future<Map<String, dynamic>?> getOldestBatchForProduct(String barcode) async {
    try {
      AppLogger.database('Getting oldest batch for: $barcode');
      final query = await _firestore
          .collection(_collection)
          .where('productBarcode', isEqualTo: barcode)
          .where('isActive', isEqualTo: true)
          .get();

      final docs = query.docs.where((doc) {
        final qty = (doc.data()['quantity'] as num?)?.toInt() ?? 0;
        return qty > 0;
      }).toList();

      if (docs.isEmpty) {
        AppLogger.warning('No active batches found for: $barcode');
        return null;
      }

      // Sort by expiryDate ascending (FIFO - oldest expiry first)
      docs.sort((a, b) {
        final aExp = a.data()['expiryDate']?.toString() ?? '';
        final bExp = b.data()['expiryDate']?.toString() ?? '';
        return aExp.compareTo(bExp);
      });

      final data = docs.first.data();
      data['id'] = docs.first.id;
      return data;
    } catch (e, st) {
      AppLogger.error('Error getting oldest batch', error: e, stackTrace: st);
      rethrow;
    }
  }
}

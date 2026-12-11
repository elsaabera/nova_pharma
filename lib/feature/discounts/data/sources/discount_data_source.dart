import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/discount_model.dart';
import '../models/discount_usage_model.dart';

/// Data source for managing discounts
class DiscountDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'discounts';
  final String _usageCollection = 'discount_usage';

  /// Fetch all discounts
  Future<List<DiscountModel>> fetchDiscounts() async {
    try {
      AppLogger.database('Fetching all discounts');

      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      final discounts = snapshot.docs
          .map((doc) => DiscountModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      AppLogger.database('Fetched ${discounts.length} discounts');
      return discounts;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch discounts',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch active discounts only
  Future<List<DiscountModel>> fetchActiveDiscounts() async {
    try {
      AppLogger.database('Fetching active discounts');

      final snapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      final discounts =
          snapshot.docs
              .map(
                (doc) => DiscountModel.fromJson({...doc.data(), 'id': doc.id}),
              )
              .where((d) => d.isValid)
              .toList()
            ..sort((a, b) => b.priority.compareTo(a.priority));

      AppLogger.database('Found ${discounts.length} active discounts');
      return discounts;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch active discounts',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch discounts by type
  Future<List<DiscountModel>> fetchDiscountsByType(DiscountType type) async {
    try {
      AppLogger.database('Fetching discounts of type: ${type.name}');

      final snapshot = await _firestore
          .collection(_collection)
          .where('type', isEqualTo: type.name)
          .get();

      final discounts =
          snapshot.docs
              .map(
                (doc) => DiscountModel.fromJson({...doc.data(), 'id': doc.id}),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      AppLogger.database('Found ${discounts.length} discounts');
      return discounts;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch discounts by type',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetch discounts by scope
  Future<List<DiscountModel>> fetchDiscountsByScope(DiscountScope scope) async {
    try {
      AppLogger.database('Fetching discounts with scope: ${scope.name}');

      final snapshot = await _firestore
          .collection(_collection)
          .where('scope', isEqualTo: scope.name)
          .get();

      final discounts =
          snapshot.docs
              .map(
                (doc) => DiscountModel.fromJson({...doc.data(), 'id': doc.id}),
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      AppLogger.database('Found ${discounts.length} discounts');
      return discounts;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch discounts by scope',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Find discount by code
  Future<DiscountModel?> findByCode(String code) async {
    try {
      AppLogger.database('Looking up discount code: $code');

      final snapshot = await _firestore
          .collection(_collection)
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        AppLogger.database('Discount code not found: $code');
        return null;
      }

      final discount = DiscountModel.fromJson({
        ...snapshot.docs.first.data(),
        'id': snapshot.docs.first.id,
      });

      AppLogger.database('Found discount: ${discount.name}');
      return discount;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to find discount by code',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Add a new discount
  Future<void> addDiscount(DiscountModel discount) async {
    try {
      AppLogger.database('Adding new discount: ${discount.id}');

      await _firestore
          .collection(_collection)
          .doc(discount.id)
          .set(discount.toJson());

      AppLogger.database('Discount added successfully: ${discount.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to add discount',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Update an existing discount
  Future<void> updateDiscount(DiscountModel discount) async {
    try {
      AppLogger.database('Updating discount: ${discount.id}');

      await _firestore
          .collection(_collection)
          .doc(discount.id)
          .update(discount.toJson());

      AppLogger.database('Discount updated successfully: ${discount.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to update discount',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Delete a discount
  Future<void> deleteDiscount(String discountId) async {
    try {
      AppLogger.database('Deleting discount: $discountId');

      await _firestore.collection(_collection).doc(discountId).delete();

      AppLogger.database('Discount deleted successfully: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to delete discount',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Activate a discount
  Future<void> activateDiscount(String discountId) async {
    try {
      AppLogger.database('Activating discount: $discountId');

      await _firestore.collection(_collection).doc(discountId).update({
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.database('Discount activated: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to activate discount',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Deactivate a discount
  Future<void> deactivateDiscount(String discountId) async {
    try {
      AppLogger.database('Deactivating discount: $discountId');

      await _firestore.collection(_collection).doc(discountId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.database('Discount deactivated: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to deactivate discount',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Record discount usage
  Future<void> recordUsage(DiscountUsageModel usage) async {
    try {
      AppLogger.database('Recording discount usage: ${usage.discountId}');

      // Add usage record
      await _firestore
          .collection(_usageCollection)
          .doc(usage.id)
          .set(usage.toJson());

      // Increment usage counter
      await _firestore.collection(_collection).doc(usage.discountId).update({
        'currentUses': FieldValue.increment(1),
        'lastUsedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.database('Discount usage recorded successfully');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to record discount usage',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get customer usage count for a discount
  Future<int> getCustomerUsageCount(
    String discountId,
    String customerId,
  ) async {
    try {
      AppLogger.database(
        'Fetching usage count for customer $customerId on discount $discountId',
      );

      final snapshot = await _firestore
          .collection(_usageCollection)
          .where('discountId', isEqualTo: discountId)
          .where('customerId', isEqualTo: customerId)
          .get();

      final count = snapshot.docs.length;
      AppLogger.database('Customer has used this discount $count times');
      return count;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to get customer usage count',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get usage history for a discount
  Future<List<DiscountUsageModel>> getDiscountUsageHistory(
    String discountId,
  ) async {
    try {
      AppLogger.database('Fetching usage history for discount: $discountId');

      final snapshot = await _firestore
          .collection(_usageCollection)
          .where('discountId', isEqualTo: discountId)
          .limit(100)
          .get();

      final usages =
          snapshot.docs
              .map(
                (doc) =>
                    DiscountUsageModel.fromJson({...doc.data(), 'id': doc.id}),
              )
              .toList()
            ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));

      AppLogger.database('Found ${usages.length} usage records');
      return usages;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch usage history',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get discount statistics
  Future<Map<String, dynamic>> getDiscountStatistics() async {
    try {
      AppLogger.database('Fetching discount statistics');

      final snapshot = await _firestore.collection(_collection).get();

      final all = snapshot.docs;
      final active = all.where((doc) => doc.data()['isActive'] == true).length;
      final inactive = all.length - active;

      // Count by type
      final byType = <String, int>{};
      for (final doc in all) {
        final type = doc.data()['type'] as String;
        byType[type] = (byType[type] ?? 0) + 1;
      }

      // Total usage
      int totalUses = 0;
      for (final doc in all) {
        totalUses += (doc.data()['currentUses'] as int? ?? 0);
      }

      // Total discount given
      final usageSnapshot = await _firestore.collection(_usageCollection).get();
      double totalDiscountAmount = 0.0;
      for (final doc in usageSnapshot.docs) {
        totalDiscountAmount += (doc.data()['discountAmount'] as num).toDouble();
      }

      final stats = {
        'total': all.length,
        'active': active,
        'inactive': inactive,
        'totalUses': totalUses,
        'totalDiscountAmount': totalDiscountAmount,
        'byType': byType,
      };

      AppLogger.database('Discount statistics: $stats');
      return stats;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to fetch discount statistics',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get applicable discounts for a purchase
  Future<List<DiscountModel>> getApplicableDiscounts({
    required double subtotal,
    required String customerId,
    List<String>? productBarcodes,
    List<String>? categoryIds,
  }) async {
    try {
      AppLogger.database('Finding applicable discounts for purchase');

      // Get all active discounts
      final activeDiscounts = await fetchActiveDiscounts();

      // Filter applicable ones
      final applicable = <DiscountModel>[];

      for (final discount in activeDiscounts) {
        // Check if valid
        if (!discount.isValid) continue;

        // Check customer eligibility
        if (!discount.isApplicableToCustomer(customerId)) continue;

        // Check scope-specific eligibility
        bool isEligible = false;

        switch (discount.scope) {
          case DiscountScope.cart:
            isEligible = true;
            break;

          case DiscountScope.product:
            if (productBarcodes != null) {
              for (final barcode in productBarcodes) {
                if (discount.isApplicableToProduct(barcode)) {
                  isEligible = true;
                  break;
                }
              }
            }
            break;

          case DiscountScope.category:
            if (categoryIds != null) {
              for (final categoryId in categoryIds) {
                if (discount.isApplicableToCategory(categoryId)) {
                  isEligible = true;
                  break;
                }
              }
            }
            break;

          case DiscountScope.customer:
            isEligible = discount.applicableCustomers.contains(customerId);
            break;
        }

        if (!isEligible) continue;

        // Check minimum requirements
        if (!discount.meetsRequirements(subtotal: subtotal, quantity: 1)) {
          continue;
        }

        // Check customer usage limits
        final usageCount = await getCustomerUsageCount(discount.id, customerId);
        if (!discount.canCustomerUse(customerId, usageCount)) continue;

        applicable.add(discount);
      }

      // Sort by priority
      applicable.sort((a, b) => b.priority.compareTo(a.priority));

      AppLogger.database('Found ${applicable.length} applicable discounts');
      return applicable;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to get applicable discounts',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

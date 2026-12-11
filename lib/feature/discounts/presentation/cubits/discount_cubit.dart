import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/discount_model.dart';
import '../../data/models/discount_usage_model.dart';
import '../../data/sources/discount_data_source.dart';
import 'discount_state.dart';

/// Cubit for managing discounts
class DiscountCubit extends Cubit<DiscountState> {
  final DiscountDataSource _dataSource;

  DiscountCubit(this._dataSource) : super(DiscountState.initial());

  /// Load all discounts
  Future<void> loadDiscounts() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final discounts = await _dataSource.fetchDiscounts();
      final statistics = await _dataSource.getDiscountStatistics();

      emit(
        state.copyWith(
          discounts: discounts,
          filteredDiscounts: discounts,
          isLoading: false,
          statistics: statistics,
        ),
      );

      AppLogger.info('Loaded ${discounts.length} discounts');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load discounts',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to load discounts: $e'),
      );
    }
  }

  /// Load active discounts only
  Future<void> loadActiveDiscounts() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final discounts = await _dataSource.fetchActiveDiscounts();

      emit(
        state.copyWith(
          discounts: discounts,
          filteredDiscounts: discounts,
          isLoading: false,
        ),
      );

      AppLogger.info('Loaded ${discounts.length} active discounts');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load active discounts',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load active discounts: $e',
        ),
      );
    }
  }

  /// Add a new discount
  Future<void> addDiscount(DiscountModel discount) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.addDiscount(discount);

      // Reload discounts to get updated list
      await loadDiscounts();

      AppLogger.info('Discount added: ${discount.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to add discount',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to add discount: $e'),
      );
    }
  }

  /// Update a discount
  Future<void> updateDiscount(DiscountModel discount) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.updateDiscount(discount);

      // Update local state
      final updatedDiscounts = state.discounts.map((d) {
        return d.id == discount.id ? discount : d;
      }).toList();

      emit(
        state.copyWith(
          discounts: updatedDiscounts,
          filteredDiscounts: _applyFilters(updatedDiscounts),
          isLoading: false,
        ),
      );

      AppLogger.info('Discount updated: ${discount.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to update discount',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to update discount: $e',
        ),
      );
    }
  }

  /// Delete a discount
  Future<void> deleteDiscount(String discountId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.deleteDiscount(discountId);

      // Remove from local state
      final updatedDiscounts = state.discounts
          .where((d) => d.id != discountId)
          .toList();

      emit(
        state.copyWith(
          discounts: updatedDiscounts,
          filteredDiscounts: _applyFilters(updatedDiscounts),
          isLoading: false,
        ),
      );

      AppLogger.info('Discount deleted: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to delete discount',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to delete discount: $e',
        ),
      );
    }
  }

  /// Activate a discount
  Future<void> activateDiscount(String discountId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.activateDiscount(discountId);

      // Update local state
      final updatedDiscounts = state.discounts.map((d) {
        return d.id == discountId ? d.copyWith(isActive: true) : d;
      }).toList();

      emit(
        state.copyWith(
          discounts: updatedDiscounts,
          filteredDiscounts: _applyFilters(updatedDiscounts),
          isLoading: false,
        ),
      );

      AppLogger.info('Discount activated: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to activate discount',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to activate discount: $e',
        ),
      );
    }
  }

  /// Deactivate a discount
  Future<void> deactivateDiscount(String discountId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.deactivateDiscount(discountId);

      // Update local state
      final updatedDiscounts = state.discounts.map((d) {
        return d.id == discountId ? d.copyWith(isActive: false) : d;
      }).toList();

      emit(
        state.copyWith(
          discounts: updatedDiscounts,
          filteredDiscounts: _applyFilters(updatedDiscounts),
          isLoading: false,
        ),
      );

      AppLogger.info('Discount deactivated: $discountId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to deactivate discount',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to deactivate discount: $e',
        ),
      );
    }
  }

  /// Record discount usage
  Future<void> recordUsage(DiscountUsageModel usage) async {
    try {
      await _dataSource.recordUsage(usage);

      // Reload to get updated usage count
      await loadDiscounts();

      AppLogger.info('Discount usage recorded: ${usage.discountId}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to record discount usage',
        error: e,
        stackTrace: stackTrace,
      );
      // Don't emit error for usage recording, just log it
    }
  }

  /// Validate and find discount by code
  Future<DiscountModel?> validateCouponCode(String code) async {
    try {
      AppLogger.info('Validating coupon code: $code');

      final discount = await _dataSource.findByCode(code);

      if (discount == null) {
        AppLogger.info('Coupon code not found: $code');
        return null;
      }

      if (!discount.isValid) {
        AppLogger.info('Coupon code is invalid or expired: $code');
        return null;
      }

      AppLogger.info('Coupon code validated: ${discount.name}');
      return discount;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to validate coupon code',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Get discount by code (without validation)
  Future<DiscountModel?> getDiscountByCode(String code) async {
    try {
      AppLogger.info('Getting discount by code: $code');
      final discount = await _dataSource.findByCode(code);
      return discount;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to get discount by code',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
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
      final applicable = await _dataSource.getApplicableDiscounts(
        subtotal: subtotal,
        customerId: customerId,
        productBarcodes: productBarcodes,
        categoryIds: categoryIds,
      );

      AppLogger.info('Found ${applicable.length} applicable discounts');
      return applicable;
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to get applicable discounts',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Filter by discount type
  void filterByType(String? type) {
    emit(state.copyWith(selectedFilter: type));

    final filtered = _applyFilters(state.discounts);
    emit(state.copyWith(filteredDiscounts: filtered));

    AppLogger.info('Filtered discounts by type: $type');
  }

  /// Filter by discount scope
  void filterByScope(String? scope) {
    emit(state.copyWith(selectedScope: scope));

    final filtered = _applyFilters(state.discounts);
    emit(state.copyWith(filteredDiscounts: filtered));

    AppLogger.info('Filtered discounts by scope: $scope');
  }

  /// Filter by status
  void filterByStatus(String? status) {
    emit(state.copyWith(selectedStatus: status));

    final filtered = _applyFilters(state.discounts);
    emit(state.copyWith(filteredDiscounts: filtered));

    AppLogger.info('Filtered discounts by status: $status');
  }

  /// Search discounts
  void searchDiscounts(String query) {
    emit(state.copyWith(searchQuery: query));

    final filtered = _applyFilters(state.discounts);
    emit(state.copyWith(filteredDiscounts: filtered));

    AppLogger.info('Searched discounts: $query');
  }

  /// Apply filters to discounts list
  List<DiscountModel> _applyFilters(List<DiscountModel> discounts) {
    var filtered = discounts;

    // Apply type filter
    if (state.selectedFilter != null && state.selectedFilter != 'all') {
      final type = DiscountType.values.firstWhere(
        (t) => t.name == state.selectedFilter,
        orElse: () => DiscountType.percentage,
      );
      filtered = filtered.where((d) => d.type == type).toList();
    }

    // Apply scope filter
    if (state.selectedScope != null && state.selectedScope != 'all') {
      final scope = DiscountScope.values.firstWhere(
        (s) => s.name == state.selectedScope,
        orElse: () => DiscountScope.cart,
      );
      filtered = filtered.where((d) => d.scope == scope).toList();
    }

    // Apply status filter
    if (state.selectedStatus != null && state.selectedStatus != 'all') {
      if (state.selectedStatus == 'active') {
        filtered = filtered.where((d) => d.isActive && d.isValid).toList();
      } else if (state.selectedStatus == 'inactive') {
        filtered = filtered.where((d) => !d.isActive).toList();
      } else if (state.selectedStatus == 'expired') {
        filtered = filtered.where((d) => !d.isValid).toList();
      }
    }

    // Apply search filter
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((d) {
        return d.name.toLowerCase().contains(query) ||
            d.description.toLowerCase().contains(query) ||
            (d.code?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }

  /// Clear error message
  void clearError() {
    emit(state.clearError());
  }
}

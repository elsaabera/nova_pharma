import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/batch_model.dart';
import '../../../pos/data/models/product_model.dart';
import '../../../pos/data/sources/remote_data_source.dart';
import '../../data/sources/batch_data_source.dart';
import 'inventory_alerts_state.dart';

/// Cubit for managing inventory alerts (low stock + expiry)
class InventoryAlertsCubit extends Cubit<InventoryAlertsState> {
  final RemoteDataSource productDataSource;
  final BatchDataSource batchDataSource;

  InventoryAlertsCubit({
    required this.productDataSource,
    required this.batchDataSource,
  }) : super(InventoryAlertsState.initial());

  /// Load all alerts
  Future<void> loadAlerts() async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading inventory alerts...');

      // Load low stock products
      await _loadLowStockAlerts();

      // Load expiry alerts
      await _loadExpiryAlerts();

      AppLogger.info('✅ Loaded all inventory alerts');
      emit(state.copyWith(isLoading: false));
    } catch (e, st) {
      AppLogger.error('❌ Error loading alerts', error: e, stackTrace: st);
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Load low stock alerts
  Future<void> _loadLowStockAlerts() async {
    try {
      AppLogger.info('Checking low stock products...');
      final productsData = await productDataSource.fetchProducts();
      final products = productsData
          .map((data) => ProductModel.fromJson(data))
          .toList();

      // Filter products that need reordering
      final lowStockProducts = products.where((product) {
        return product.needsReorder;
      }).toList();

      // Filter products that are out of stock
      final outOfStockProducts = products.where((product) {
        return product.stock == 0;
      }).toList();

      AppLogger.warning(
        '⚠️ Found ${lowStockProducts.length} low stock and ${outOfStockProducts.length} out of stock products',
      );

      emit(
        state.copyWith(
          lowStockProducts: lowStockProducts,
          outOfStockProducts: outOfStockProducts,
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        '❌ Error loading low stock alerts',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Load expiry alerts
  Future<void> _loadExpiryAlerts() async {
    try {
      AppLogger.info('Checking expired batches...');

      // Get expired batches
      final expiredData = await batchDataSource.fetchExpiredBatches();
      final expiredBatches = expiredData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      // Get near-expiry batches (30 days)
      final nearExpiryData = await batchDataSource.fetchNearExpiryBatches(
        days: 30,
      );
      final nearExpiryBatches = nearExpiryData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      AppLogger.warning(
        '⚠️ Found ${expiredBatches.length} expired and ${nearExpiryBatches.length} near-expiry batches',
      );

      emit(
        state.copyWith(
          expiredBatches: expiredBatches,
          nearExpiryBatches: nearExpiryBatches,
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        '❌ Error loading expiry alerts',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Refresh all alerts
  Future<void> refreshAlerts() async {
    AppLogger.info('Refreshing alerts...');
    await loadAlerts();
  }

  /// Get total alert count
  int get totalAlertCount =>
      state.lowStockProducts.length +
      state.outOfStockProducts.length +
      state.expiredBatches.length +
      state.nearExpiryBatches.length;

  /// Get critical alert count (out of stock + expired)
  int get criticalAlertCount =>
      state.outOfStockProducts.length + state.expiredBatches.length;

  /// Get warning alert count (low stock + near expiry)
  int get warningAlertCount =>
      state.lowStockProducts.length + state.nearExpiryBatches.length;

  /// Check if there are any alerts
  bool get hasAlerts => totalAlertCount > 0;

  /// Check if there are critical alerts
  bool get hasCriticalAlerts => criticalAlertCount > 0;

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}

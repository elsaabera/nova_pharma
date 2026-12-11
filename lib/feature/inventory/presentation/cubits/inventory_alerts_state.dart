import '../../../pos/data/models/batch_model.dart';
import '../../../pos/data/models/product_model.dart';

class InventoryAlertsState {
  final List<ProductModel> lowStockProducts;
  final List<ProductModel> outOfStockProducts;
  final List<BatchModel> expiredBatches;
  final List<BatchModel> nearExpiryBatches;
  final bool isLoading;
  final String? error;

  InventoryAlertsState({
    required this.lowStockProducts,
    required this.outOfStockProducts,
    required this.expiredBatches,
    required this.nearExpiryBatches,
    required this.isLoading,
    this.error,
  });

  factory InventoryAlertsState.initial() => InventoryAlertsState(
    lowStockProducts: [],
    outOfStockProducts: [],
    expiredBatches: [],
    nearExpiryBatches: [],
    isLoading: false,
  );

  InventoryAlertsState copyWith({
    List<ProductModel>? lowStockProducts,
    List<ProductModel>? outOfStockProducts,
    List<BatchModel>? expiredBatches,
    List<BatchModel>? nearExpiryBatches,
    bool? isLoading,
    String? error,
  }) {
    return InventoryAlertsState(
      lowStockProducts: lowStockProducts ?? this.lowStockProducts,
      outOfStockProducts: outOfStockProducts ?? this.outOfStockProducts,
      expiredBatches: expiredBatches ?? this.expiredBatches,
      nearExpiryBatches: nearExpiryBatches ?? this.nearExpiryBatches,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Get total alert count
  int get totalAlerts =>
      lowStockProducts.length +
      outOfStockProducts.length +
      expiredBatches.length +
      nearExpiryBatches.length;

  /// Get critical alerts count (out of stock + expired)
  int get criticalAlerts => outOfStockProducts.length + expiredBatches.length;

  /// Get warning alerts count (low stock + near expiry)
  int get warningAlerts => lowStockProducts.length + nearExpiryBatches.length;
}

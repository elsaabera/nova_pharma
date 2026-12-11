import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/analytics_data_source.dart';

// ── Analytics Model ───────────────────────────────────────────────────────────

class SalesAnalytics {
  final double totalRevenue;
  final int totalInvoices;
  final double avgOrderValue;
  final Map<String, double> revenueByDay; // date string -> revenue
  final Map<String, double> revenueByMonth; // "YYYY-MM" -> revenue
  final Map<String, int> topProducts; // product name -> quantity sold
  final Map<String, double> salesByEmployee; // employee name -> total sales
  final double totalReturnsAmount;
  final int totalReturns;
  final double returnRate; // returns / invoices * 100

  const SalesAnalytics({
    this.totalRevenue = 0,
    this.totalInvoices = 0,
    this.avgOrderValue = 0,
    this.revenueByDay = const {},
    this.revenueByMonth = const {},
    this.topProducts = const {},
    this.salesByEmployee = const {},
    this.totalReturnsAmount = 0,
    this.totalReturns = 0,
    this.returnRate = 0,
  });
}

class InventoryAnalytics {
  final int totalProducts;
  final int outOfStockCount;
  final int lowStockCount;
  final double totalInventoryValue; // stock * costPrice
  final double totalRetailValue; // stock * price
  final int expiredBatchCount;
  final int nearExpiryBatchCount;
  final Map<String, int> stockByCategory; // categoryId -> total stock

  const InventoryAnalytics({
    this.totalProducts = 0,
    this.outOfStockCount = 0,
    this.lowStockCount = 0,
    this.totalInventoryValue = 0,
    this.totalRetailValue = 0,
    this.expiredBatchCount = 0,
    this.nearExpiryBatchCount = 0,
    this.stockByCategory = const {},
  });
}

// ── State ─────────────────────────────────────────────────────────────────────

class AnalyticsState extends Equatable {
  final SalesAnalytics sales;
  final InventoryAnalytics inventory;
  final bool isLoading;
  final String? error;
  final DateTime rangeFrom;
  final DateTime rangeTo;

  AnalyticsState({
    this.sales = const SalesAnalytics(),
    this.inventory = const InventoryAnalytics(),
    this.isLoading = false,
    this.error,
    DateTime? rangeFrom,
    DateTime? rangeTo,
  }) : rangeFrom =
           rangeFrom ?? DateTime(DateTime.now().year, DateTime.now().month, 1),
       rangeTo = rangeTo ?? DateTime.now();

  AnalyticsState copyWith({
    SalesAnalytics? sales,
    InventoryAnalytics? inventory,
    bool? isLoading,
    String? error,
    DateTime? rangeFrom,
    DateTime? rangeTo,
  }) {
    return AnalyticsState(
      sales: sales ?? this.sales,
      inventory: inventory ?? this.inventory,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      rangeFrom: rangeFrom ?? this.rangeFrom,
      rangeTo: rangeTo ?? this.rangeTo,
    );
  }

  @override
  List<Object?> get props => [
    sales,
    inventory,
    isLoading,
    error,
    rangeFrom,
    rangeTo,
  ];
}

// ── Cubit ─────────────────────────────────────────────────────────────────────

class AnalyticsCubit extends Cubit<AnalyticsState> {
  final AnalyticsDataSource _dataSource;

  AnalyticsCubit(this._dataSource) : super(AnalyticsState());

  /// Load all analytics data for the current range
  Future<void> loadAnalytics() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      // Load in parallel
      final results = await Future.wait([
        _dataSource.fetchAllInvoices(),
        _dataSource.fetchAllProducts(),
        _dataSource.fetchAllReturns(),
        _dataSource.fetchAllBatches(),
      ]);

      final invoices = results[0];
      final products = results[1];
      final returns = results[2];
      final batches = results[3];

      final sales = _calculateSalesAnalytics(
        invoices,
        returns,
        state.rangeFrom,
        state.rangeTo,
      );
      final inventory = _calculateInventoryAnalytics(products, batches);

      emit(
        state.copyWith(sales: sales, inventory: inventory, isLoading: false),
      );

      AppLogger.info('Analytics loaded successfully');
    } catch (e, st) {
      AppLogger.error('Failed to load analytics', error: e, stackTrace: st);
      emit(
        state.copyWith(isLoading: false, error: 'Failed to load analytics: $e'),
      );
    }
  }

  /// Update date range and reload
  Future<void> setDateRange(DateTime from, DateTime to) async {
    emit(state.copyWith(rangeFrom: from, rangeTo: to));
    await loadAnalytics();
  }

  // ── Calculation Helpers ───────────────────────────────────────────────────

  SalesAnalytics _calculateSalesAnalytics(
    List<Map<String, dynamic>> allInvoices,
    List<Map<String, dynamic>> returns,
    DateTime from,
    DateTime to,
  ) {
    // Filter invoices by date range
    final invoices = allInvoices.where((inv) {
      final dateStr = inv['date'] as String?;
      if (dateStr == null) return false;
      final date = DateTime.tryParse(dateStr);
      if (date == null) return false;
      return date.isAfter(from.subtract(const Duration(days: 1))) &&
          date.isBefore(to.add(const Duration(days: 1)));
    }).toList();

    if (invoices.isEmpty) return const SalesAnalytics();

    // Total revenue and invoice count
    final totalRevenue = invoices.fold<double>(
      0,
      (sum, inv) => sum + ((inv['total'] as num?)?.toDouble() ?? 0.0),
    );
    final totalInvoices = invoices.length;
    final avgOrderValue = totalInvoices > 0
        ? totalRevenue / totalInvoices
        : 0.0;

    // Revenue by day
    final Map<String, double> revenueByDay = {};
    final Map<String, double> revenueByMonth = {};
    for (final inv in invoices) {
      final dateStr = inv['date'] as String?;
      if (dateStr == null) continue;
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;
      final dayKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      final amount = (inv['total'] as num?)?.toDouble() ?? 0.0;
      revenueByDay[dayKey] = (revenueByDay[dayKey] ?? 0) + amount;
      revenueByMonth[monthKey] = (revenueByMonth[monthKey] ?? 0) + amount;
    }

    // Top products by quantity sold
    final Map<String, int> topProducts = {};
    for (final inv in invoices) {
      final products = inv['products'] as List<dynamic>?;
      if (products == null) continue;
      for (final p in products) {
        final name =
            (p as Map<String, dynamic>)['name'] as String? ?? 'Unknown';
        final qty = (p['quantity'] as num?)?.toInt() ?? 1;
        topProducts[name] = (topProducts[name] ?? 0) + qty;
      }
    }

    // Sort top products by quantity
    final sortedProducts = Map.fromEntries(
      topProducts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    // Sales by employee
    final Map<String, double> salesByEmployee = {};
    for (final inv in invoices) {
      final employeeName = inv['employeeName'] as String? ?? 'Unknown';
      final amount = (inv['total'] as num?)?.toDouble() ?? 0.0;
      salesByEmployee[employeeName] =
          (salesByEmployee[employeeName] ?? 0) + amount;
    }

    // Returns
    final totalReturnsAmount = returns.fold<double>(
      0,
      (sum, r) => sum + ((r['totalAmount'] as num?)?.toDouble() ?? 0.0),
    );
    final returnRate = totalInvoices > 0
        ? (returns.length / totalInvoices) * 100
        : 0.0;

    return SalesAnalytics(
      totalRevenue: totalRevenue,
      totalInvoices: totalInvoices,
      avgOrderValue: avgOrderValue,
      revenueByDay: revenueByDay,
      revenueByMonth: revenueByMonth,
      topProducts: sortedProducts,
      salesByEmployee: salesByEmployee,
      totalReturnsAmount: totalReturnsAmount,
      totalReturns: returns.length,
      returnRate: returnRate,
    );
  }

  InventoryAnalytics _calculateInventoryAnalytics(
    List<Map<String, dynamic>> products,
    List<Map<String, dynamic>> batches,
  ) {
    if (products.isEmpty) return const InventoryAnalytics();

    int outOfStock = 0;
    int lowStock = 0;
    double inventoryValue = 0;
    double retailValue = 0;
    final Map<String, int> stockByCategory = {};

    for (final p in products) {
      final stock = (p['stock'] as num?)?.toInt() ?? 0;
      final reorderLevel = (p['reorderLevel'] as num?)?.toInt();
      final price = (p['price'] as num?)?.toDouble() ?? 0.0;
      final costPrice = (p['costPrice'] as num?)?.toDouble() ?? price * 0.7;
      final categoryId = p['categoryId'] as String? ?? 'Uncategorized';

      if (stock == 0) outOfStock++;
      if (reorderLevel != null && stock > 0 && stock <= reorderLevel)
        lowStock++;

      inventoryValue += stock * costPrice;
      retailValue += stock * price;

      stockByCategory[categoryId] = (stockByCategory[categoryId] ?? 0) + stock;
    }

    // Batch expiry analytics
    final now = DateTime.now();
    final in30Days = now.add(const Duration(days: 30));
    int expiredCount = 0;
    int nearExpiryCount = 0;

    for (final b in batches) {
      final isActive = b['isActive'] as bool? ?? true;
      if (!isActive) continue;
      final qty = (b['quantity'] as num?)?.toInt() ?? 0;
      if (qty <= 0) continue;

      final expiryRaw = b['expiryDate'];
      DateTime? expiry;
      if (expiryRaw is Timestamp) {
        expiry = expiryRaw.toDate();
      } else if (expiryRaw is String) {
        expiry = DateTime.tryParse(expiryRaw);
      }
      if (expiry == null) continue;

      if (expiry.isBefore(now)) {
        expiredCount++;
      } else if (expiry.isBefore(in30Days)) {
        nearExpiryCount++;
      }
    }

    return InventoryAnalytics(
      totalProducts: products.length,
      outOfStockCount: outOfStock,
      lowStockCount: lowStock,
      totalInventoryValue: inventoryValue,
      totalRetailValue: retailValue,
      expiredBatchCount: expiredCount,
      nearExpiryBatchCount: nearExpiryCount,
      stockByCategory: stockByCategory,
    );
  }

  void clearError() => emit(state.copyWith(error: null));
}

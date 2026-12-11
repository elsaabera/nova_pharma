import '../../../pos/data/models/batch_model.dart';

class BatchState {
  final List<BatchModel> batches;
  final List<BatchModel> filteredBatches;
  final List<BatchModel> expiredBatches;
  final List<BatchModel> nearExpiryBatches;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String? expiryFilter; // expired, nearExpiry, good, null (all)
  final String? selectedProductBarcode;

  BatchState({
    required this.batches,
    required this.filteredBatches,
    required this.expiredBatches,
    required this.nearExpiryBatches,
    required this.isLoading,
    this.error,
    this.searchQuery = '',
    this.expiryFilter,
    this.selectedProductBarcode,
  });

  factory BatchState.initial() => BatchState(
    batches: [],
    filteredBatches: [],
    expiredBatches: [],
    nearExpiryBatches: [],
    isLoading: false,
  );

  BatchState copyWith({
    List<BatchModel>? batches,
    List<BatchModel>? filteredBatches,
    List<BatchModel>? expiredBatches,
    List<BatchModel>? nearExpiryBatches,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? expiryFilter,
    String? selectedProductBarcode,
  }) {
    return BatchState(
      batches: batches ?? this.batches,
      filteredBatches: filteredBatches ?? this.filteredBatches,
      expiredBatches: expiredBatches ?? this.expiredBatches,
      nearExpiryBatches: nearExpiryBatches ?? this.nearExpiryBatches,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      expiryFilter: expiryFilter,
      selectedProductBarcode:
          selectedProductBarcode ?? this.selectedProductBarcode,
    );
  }

  /// Get total alert count
  int get totalAlerts => expiredBatches.length + nearExpiryBatches.length;
}

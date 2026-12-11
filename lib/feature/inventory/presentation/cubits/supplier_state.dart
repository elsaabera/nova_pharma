import '../../../pos/data/models/supplier_model.dart';

class SupplierState {
  final List<SupplierModel> suppliers;
  final List<SupplierModel> filteredSuppliers;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final bool? showActiveOnly;

  SupplierState({
    required this.suppliers,
    required this.filteredSuppliers,
    required this.isLoading,
    this.error,
    this.searchQuery = '',
    this.showActiveOnly,
  });

  factory SupplierState.initial() =>
      SupplierState(suppliers: [], filteredSuppliers: [], isLoading: false);

  SupplierState copyWith({
    List<SupplierModel>? suppliers,
    List<SupplierModel>? filteredSuppliers,
    bool? isLoading,
    String? error,
    String? searchQuery,
    bool? showActiveOnly,
  }) {
    return SupplierState(
      suppliers: suppliers ?? this.suppliers,
      filteredSuppliers: filteredSuppliers ?? this.filteredSuppliers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      showActiveOnly: showActiveOnly ?? this.showActiveOnly,
    );
  }
}

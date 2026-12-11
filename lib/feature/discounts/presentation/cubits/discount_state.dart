import 'package:equatable/equatable.dart';
import '../../data/models/discount_model.dart';

/// State for discount management
class DiscountState extends Equatable {
  final List<DiscountModel> discounts;
  final List<DiscountModel> filteredDiscounts;
  final bool isLoading;
  final String? error;
  final String? selectedFilter; // Type filter
  final String? selectedScope; // Scope filter
  final String? selectedStatus; // active/inactive
  final String searchQuery;
  final Map<String, dynamic> statistics;

  const DiscountState({
    this.discounts = const [],
    this.filteredDiscounts = const [],
    this.isLoading = false,
    this.error,
    this.selectedFilter,
    this.selectedScope,
    this.selectedStatus,
    this.searchQuery = '',
    this.statistics = const {},
  });

  /// Initial state
  factory DiscountState.initial() {
    return const DiscountState(
      statistics: {
        'total': 0,
        'active': 0,
        'inactive': 0,
        'totalUses': 0,
        'totalDiscountAmount': 0.0,
      },
    );
  }

  /// Copy with method
  DiscountState copyWith({
    List<DiscountModel>? discounts,
    List<DiscountModel>? filteredDiscounts,
    bool? isLoading,
    String? error,
    String? selectedFilter,
    String? selectedScope,
    String? selectedStatus,
    String? searchQuery,
    Map<String, dynamic>? statistics,
  }) {
    return DiscountState(
      discounts: discounts ?? this.discounts,
      filteredDiscounts: filteredDiscounts ?? this.filteredDiscounts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedScope: selectedScope ?? this.selectedScope,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      searchQuery: searchQuery ?? this.searchQuery,
      statistics: statistics ?? this.statistics,
    );
  }

  /// Clear error
  DiscountState clearError() {
    return copyWith(error: null);
  }

  @override
  List<Object?> get props => [
    discounts,
    filteredDiscounts,
    isLoading,
    error,
    selectedFilter,
    selectedScope,
    selectedStatus,
    searchQuery,
    statistics,
  ];
}

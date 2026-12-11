import 'package:equatable/equatable.dart';
import '../../data/models/return_model.dart';

/// State for return management
class ReturnState extends Equatable {
  final List<ReturnModel> returns;
  final List<ReturnModel> filteredReturns;
  final bool isLoading;
  final String? error;
  final String?
  selectedFilter; // 'all', 'pending', 'approved', 'rejected', 'completed'
  final String searchQuery;
  final Map<String, int> statistics;

  const ReturnState({
    this.returns = const [],
    this.filteredReturns = const [],
    this.isLoading = false,
    this.error,
    this.selectedFilter,
    this.searchQuery = '',
    this.statistics = const {},
  });

  /// Get returns by status
  List<ReturnModel> get pendingReturns =>
      returns.where((r) => r.status == ReturnStatus.pending).toList();

  List<ReturnModel> get approvedReturns =>
      returns.where((r) => r.status == ReturnStatus.approved).toList();

  List<ReturnModel> get rejectedReturns =>
      returns.where((r) => r.status == ReturnStatus.rejected).toList();

  List<ReturnModel> get completedReturns =>
      returns.where((r) => r.status == ReturnStatus.completed).toList();

  /// Total return amount
  double get totalReturnAmount {
    return returns.fold(0.0, (sum, returnItem) => sum + returnItem.totalAmount);
  }

  /// Pending returns count
  int get pendingCount => pendingReturns.length;

  ReturnState copyWith({
    List<ReturnModel>? returns,
    List<ReturnModel>? filteredReturns,
    bool? isLoading,
    String? error,
    String? selectedFilter,
    String? searchQuery,
    Map<String, int>? statistics,
  }) {
    return ReturnState(
      returns: returns ?? this.returns,
      filteredReturns: filteredReturns ?? this.filteredReturns,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      statistics: statistics ?? this.statistics,
    );
  }

  ReturnState clearError() {
    return copyWith(error: null);
  }

  @override
  List<Object?> get props => [
    returns,
    filteredReturns,
    isLoading,
    error,
    selectedFilter,
    searchQuery,
    statistics,
  ];
}

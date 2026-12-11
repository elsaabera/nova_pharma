import 'package:equatable/equatable.dart';
import '../../data/models/branch_model.dart';

class BranchState extends Equatable {
  final List<BranchModel> branches;
  final List<BranchModel> filteredBranches;
  final BranchModel? selectedBranch;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final bool? filterActive;

  const BranchState({
    this.branches = const [],
    this.filteredBranches = const [],
    this.selectedBranch,
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.filterActive,
  });

  BranchState copyWith({
    List<BranchModel>? branches,
    List<BranchModel>? filteredBranches,
    BranchModel? selectedBranch,
    bool? isLoading,
    String? error,
    String? searchQuery,
    bool? filterActive,
  }) {
    return BranchState(
      branches: branches ?? this.branches,
      filteredBranches: filteredBranches ?? this.filteredBranches,
      selectedBranch: selectedBranch ?? this.selectedBranch,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      filterActive: filterActive ?? this.filterActive,
    );
  }

  @override
  List<Object?> get props => [
        branches,
        filteredBranches,
        selectedBranch,
        isLoading,
        error,
        searchQuery,
        filterActive,
      ];
}

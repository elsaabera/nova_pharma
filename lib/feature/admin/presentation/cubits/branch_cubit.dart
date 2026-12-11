import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/branch_model.dart';
import '../../data/sources/branch_data_source.dart';
import 'branch_state.dart';

/// Cubit for managing branches in multi-branch pharmacy support
class BranchCubit extends Cubit<BranchState> {
  final BranchDataSource _dataSource;

  BranchCubit(this._dataSource) : super(const BranchState());

  /// Load all branches
  Future<void> loadBranches() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final branches = await _dataSource.fetchBranches();

      emit(
        state.copyWith(
          branches: branches,
          filteredBranches: branches,
          isLoading: false,
        ),
      );

      AppLogger.info('Loaded ${branches.length} branches');
    } catch (e, st) {
      AppLogger.error('Failed to load branches', error: e, stackTrace: st);
      // Silently fail - branches are non-critical, don't block the app
      emit(
        state.copyWith(
          isLoading: false,
          error: null, // suppress error toast
          branches: const [],
          filteredBranches: const [],
        ),
      );
    }
  }

  /// Load only active branches
  Future<void> loadActiveBranches() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final branches = await _dataSource.fetchBranches(activeOnly: true);

      emit(
        state.copyWith(
          branches: branches,
          filteredBranches: branches,
          isLoading: false,
        ),
      );

      AppLogger.info('Loaded ${branches.length} active branches');
    } catch (e, st) {
      AppLogger.error(
        'Failed to load active branches',
        error: e,
        stackTrace: st,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to load branches: $e'),
      );
    }
  }

  /// Add a new branch
  Future<void> addBranch(BranchModel branch) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.addBranch(branch);

      // Reload branches
      await loadBranches();

      AppLogger.info('Branch added: ${branch.name}');
    } catch (e, st) {
      AppLogger.error('Failed to add branch', error: e, stackTrace: st);
      emit(state.copyWith(isLoading: false, error: 'Failed to add branch: $e'));
    }
  }

  /// Update an existing branch
  Future<void> updateBranch(BranchModel branch) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.updateBranch(branch.id, branch.toJson());

      // Update local state
      final updatedBranches = state.branches.map((b) {
        return b.id == branch.id ? branch : b;
      }).toList();

      emit(
        state.copyWith(
          branches: updatedBranches,
          filteredBranches: _applyFilters(updatedBranches),
          isLoading: false,
        ),
      );

      AppLogger.info('Branch updated: ${branch.name}');
    } catch (e, st) {
      AppLogger.error('Failed to update branch', error: e, stackTrace: st);
      emit(
        state.copyWith(isLoading: false, error: 'Failed to update branch: $e'),
      );
    }
  }

  /// Delete a branch
  Future<void> deleteBranch(String id) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.deleteBranch(id);

      // Remove from local state
      final updatedBranches = state.branches.where((b) => b.id != id).toList();

      emit(
        state.copyWith(
          branches: updatedBranches,
          filteredBranches: _applyFilters(updatedBranches),
          isLoading: false,
        ),
      );

      AppLogger.info('Branch deleted: $id');
    } catch (e, st) {
      AppLogger.error('Failed to delete branch', error: e, stackTrace: st);
      emit(
        state.copyWith(isLoading: false, error: 'Failed to delete branch: $e'),
      );
    }
  }

  /// Toggle branch active status
  Future<void> toggleBranchStatus(String id, bool isActive) async {
    try {
      await _dataSource.toggleBranchStatus(id, isActive);

      // Update local state
      final updatedBranches = state.branches.map((b) {
        return b.id == id ? b.copyWith(isActive: isActive) : b;
      }).toList();

      emit(
        state.copyWith(
          branches: updatedBranches,
          filteredBranches: _applyFilters(updatedBranches),
        ),
      );

      AppLogger.info(
        'Branch $id status toggled to ${isActive ? "Active" : "Inactive"}',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to toggle branch status',
        error: e,
        stackTrace: st,
      );
      emit(state.copyWith(error: 'Failed to update status: $e'));
    }
  }

  /// Select a branch (for current session context)
  void selectBranch(BranchModel? branch) {
    emit(state.copyWith(selectedBranch: branch));
    debugPrint('📍 Selected branch: ${branch?.name ?? "None"}');
  }

  /// Search branches by name or address
  void searchBranches(String query) {
    emit(state.copyWith(searchQuery: query));
    final filtered = _applyFilters(state.branches);
    emit(state.copyWith(filteredBranches: filtered));
  }

  /// Filter branches by active status
  void filterByStatus(bool? isActive) {
    emit(state.copyWith(filterActive: isActive));
    final filtered = _applyFilters(state.branches);
    emit(state.copyWith(filteredBranches: filtered));
  }

  /// Apply filters to branch list
  List<BranchModel> _applyFilters(List<BranchModel> branches) {
    var filtered = branches;

    // Apply active filter
    if (state.filterActive != null) {
      filtered = filtered
          .where((b) => b.isActive == state.filterActive)
          .toList();
    }

    // Apply search filter
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((b) {
        return b.name.toLowerCase().contains(query) ||
            (b.address?.toLowerCase().contains(query) ?? false) ||
            (b.phone?.toLowerCase().contains(query) ?? false) ||
            (b.email?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }

  /// Get branches for a specific manager
  Future<List<BranchModel>> getBranchesForManager(String managerId) async {
    try {
      return await _dataSource.fetchBranchesByManager(managerId);
    } catch (e) {
      AppLogger.error('Failed to get branches for manager', error: e);
      return [];
    }
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}

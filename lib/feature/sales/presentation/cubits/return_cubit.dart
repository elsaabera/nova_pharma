import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/return_model.dart';
import '../../data/sources/return_data_source.dart';
import 'return_state.dart';

/// Cubit for managing returns and refunds
class ReturnCubit extends Cubit<ReturnState> {
  final ReturnDataSource _dataSource;

  ReturnCubit(this._dataSource) : super(const ReturnState());

  /// Load all returns
  Future<void> loadReturns() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final returns = await _dataSource.fetchReturns();
      final statistics = await _dataSource.getReturnStatistics();

      emit(
        state.copyWith(
          returns: returns,
          filteredReturns: returns,
          isLoading: false,
          statistics: statistics,
        ),
      );

      AppLogger.info('Loaded ${returns.length} returns');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load returns',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to load returns: $e'),
      );
    }
  }

  /// Load returns by invoice
  Future<void> loadReturnsByInvoice(String invoiceId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final returns = await _dataSource.fetchReturnsByInvoice(invoiceId);

      emit(
        state.copyWith(
          returns: returns,
          filteredReturns: returns,
          isLoading: false,
        ),
      );

      AppLogger.info('Loaded ${returns.length} returns for invoice $invoiceId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load returns for invoice',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load returns for invoice: $e',
        ),
      );
    }
  }

  /// Load returns by customer
  Future<void> loadReturnsByCustomer(String customerId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final returns = await _dataSource.fetchReturnsByCustomer(customerId);

      emit(
        state.copyWith(
          returns: returns,
          filteredReturns: returns,
          isLoading: false,
        ),
      );

      AppLogger.info('Loaded ${returns.length} returns for customer');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load returns for customer',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load returns for customer: $e',
        ),
      );
    }
  }

  /// Add a new return
  Future<void> addReturn(ReturnModel returnModel) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.addReturn(returnModel);

      // Reload returns to get updated list
      await loadReturns();

      AppLogger.info('Return added: ${returnModel.id}');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to add return', error: e, stackTrace: stackTrace);
      emit(state.copyWith(isLoading: false, error: 'Failed to add return: $e'));
    }
  }

  /// Update a return
  Future<void> updateReturn(ReturnModel returnModel) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.updateReturn(returnModel);

      // Update local state
      final updatedReturns = state.returns.map((r) {
        return r.id == returnModel.id ? returnModel : r;
      }).toList();

      emit(
        state.copyWith(
          returns: updatedReturns,
          filteredReturns: _applyFilters(updatedReturns),
          isLoading: false,
        ),
      );

      AppLogger.info('Return updated: ${returnModel.id}');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to update return',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to update return: $e'),
      );
    }
  }

  /// Approve a return
  Future<void> approveReturn(
    String returnId,
    String processedBy, {
    String? refundReference,
    RefundMethod? refundMethod,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.approveReturn(
        returnId,
        processedBy,
        refundReference: refundReference,
        refundMethod: refundMethod,
      );

      // Reload returns to get updated state
      await loadReturns();

      AppLogger.info('Return approved: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to approve return',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to approve return: $e'),
      );
    }
  }

  /// Reject a return
  Future<void> rejectReturn(
    String returnId,
    String processedBy,
    String reason,
  ) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.rejectReturn(returnId, processedBy, reason);

      // Reload returns to get updated state
      await loadReturns();

      AppLogger.info('Return rejected: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to reject return',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to reject return: $e'),
      );
    }
  }

  /// Complete a return
  Future<void> completeReturn(String returnId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.completeReturn(returnId);

      // Reload returns to get updated state
      await loadReturns();

      AppLogger.info('Return completed: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to complete return',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to complete return: $e',
        ),
      );
    }
  }

  /// Delete a return (admin only)
  Future<void> deleteReturn(String returnId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.deleteReturn(returnId);

      // Remove from local state
      final updatedReturns = state.returns
          .where((r) => r.id != returnId)
          .toList();

      emit(
        state.copyWith(
          returns: updatedReturns,
          filteredReturns: _applyFilters(updatedReturns),
          isLoading: false,
        ),
      );

      AppLogger.info('Return deleted: $returnId');
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to delete return',
        error: e,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(isLoading: false, error: 'Failed to delete return: $e'),
      );
    }
  }

  /// Filter returns by status
  void filterByStatus(String? status) {
    emit(state.copyWith(selectedFilter: status));

    final filtered = _applyFilters(state.returns);
    emit(state.copyWith(filteredReturns: filtered));

    AppLogger.info('Filtered returns by status: $status');
  }

  /// Search returns
  void searchReturns(String query) {
    emit(state.copyWith(searchQuery: query));

    final filtered = _applyFilters(state.returns);
    emit(state.copyWith(filteredReturns: filtered));

    AppLogger.info('Searched returns: $query');
  }

  /// Apply filters to returns list
  List<ReturnModel> _applyFilters(List<ReturnModel> returns) {
    var filtered = returns;

    // Apply status filter
    if (state.selectedFilter != null && state.selectedFilter != 'all') {
      final status = ReturnStatus.values.firstWhere(
        (s) => s.name == state.selectedFilter,
        orElse: () => ReturnStatus.pending,
      );
      filtered = filtered.where((r) => r.status == status).toList();
    }

    // Apply search filter
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        return r.invoiceId.toLowerCase().contains(query) ||
            r.customerId.toLowerCase().contains(query) ||
            (r.customerName?.toLowerCase().contains(query) ?? false) ||
            (r.customerEmail?.toLowerCase().contains(query) ?? false) ||
            r.id.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  /// Clear error message
  void clearError() {
    emit(state.clearError());
  }
}

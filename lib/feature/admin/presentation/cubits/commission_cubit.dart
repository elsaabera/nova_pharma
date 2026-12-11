import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/commission_model.dart';
import '../../data/sources/commission_data_source.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class CommissionState extends Equatable {
  final List<CommissionModel> commissions;
  final List<CommissionModel> filteredCommissions;
  final bool isLoading;
  final String? error;
  final int filterMonth;
  final int filterYear;
  final CommissionStatus? filterStatus;
  final double totalPending;
  final double totalPaid;

  const CommissionState({
    this.commissions = const [],
    this.filteredCommissions = const [],
    this.isLoading = false,
    this.error,
    this.filterMonth = 0,
    this.filterYear = 0,
    this.filterStatus,
    this.totalPending = 0,
    this.totalPaid = 0,
  });

  CommissionState copyWith({
    List<CommissionModel>? commissions,
    List<CommissionModel>? filteredCommissions,
    bool? isLoading,
    String? error,
    int? filterMonth,
    int? filterYear,
    CommissionStatus? filterStatus,
    double? totalPending,
    double? totalPaid,
  }) {
    return CommissionState(
      commissions: commissions ?? this.commissions,
      filteredCommissions: filteredCommissions ?? this.filteredCommissions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filterMonth: filterMonth ?? this.filterMonth,
      filterYear: filterYear ?? this.filterYear,
      filterStatus: filterStatus ?? this.filterStatus,
      totalPending: totalPending ?? this.totalPending,
      totalPaid: totalPaid ?? this.totalPaid,
    );
  }

  @override
  List<Object?> get props => [
    commissions,
    filteredCommissions,
    isLoading,
    error,
    filterMonth,
    filterYear,
    filterStatus,
    totalPending,
    totalPaid,
  ];
}

// ── Cubit ─────────────────────────────────────────────────────────────────────

class CommissionCubit extends Cubit<CommissionState> {
  final CommissionDataSource _dataSource;

  CommissionCubit(this._dataSource) : super(const CommissionState());

  /// Load all commissions (admin)
  Future<void> loadAll() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final commissions = await _dataSource.fetchAllCommissions();
      final totals = _calcTotals(commissions);
      emit(
        state.copyWith(
          commissions: commissions,
          filteredCommissions: _applyFilters(commissions),
          isLoading: false,
          totalPending: totals['pending']!,
          totalPaid: totals['paid']!,
        ),
      );
      AppLogger.info('Loaded ${commissions.length} commission records');
    } catch (e, st) {
      AppLogger.error('Failed to load commissions', error: e, stackTrace: st);
      // Silently fail until Firestore rules are deployed
      emit(
        state.copyWith(
          isLoading: false,
          error: null,
          commissions: const [],
          filteredCommissions: const [],
        ),
      );
    }
  }

  /// Calculate commissions for a period and load results
  Future<void> calculateForPeriod(
    int month,
    int year,
    Map<String, double> rates,
  ) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final commissions = await _dataSource.calculateCommissionsForPeriod(
        month,
        year,
        rates,
      );
      final totals = _calcTotals(commissions);
      emit(
        state.copyWith(
          commissions: commissions,
          filteredCommissions: commissions,
          isLoading: false,
          filterMonth: month,
          filterYear: year,
          totalPending: totals['pending']!,
          totalPaid: totals['paid']!,
        ),
      );
      AppLogger.info(
        'Calculated ${commissions.length} commissions for $month/$year',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to calculate commissions',
        error: e,
        stackTrace: st,
      );
      emit(state.copyWith(isLoading: false, error: 'Failed to calculate: $e'));
    }
  }

  /// Approve a commission
  Future<void> approveCommission(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      await _dataSource.updateStatus(
        id,
        CommissionStatus.approved,
        actionBy: user?.email ?? 'Admin',
      );
      _updateLocalStatus(
        id,
        CommissionStatus.approved,
        approvedBy: user?.email,
      );
      AppLogger.info('Commission approved: $id');
    } catch (e, st) {
      AppLogger.error('Failed to approve commission', error: e, stackTrace: st);
      emit(state.copyWith(error: 'Failed to approve: $e'));
    }
  }

  /// Mark a commission as paid
  Future<void> markAsPaid(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      await _dataSource.updateStatus(
        id,
        CommissionStatus.paid,
        actionBy: user?.email ?? 'Admin',
      );
      _updateLocalStatus(id, CommissionStatus.paid, paidBy: user?.email);
      AppLogger.info('Commission marked as paid: $id');
    } catch (e, st) {
      AppLogger.error('Failed to mark as paid', error: e, stackTrace: st);
      emit(state.copyWith(error: 'Failed to mark as paid: $e'));
    }
  }

  /// Reject a commission
  Future<void> rejectCommission(String id, String reason) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      await _dataSource.updateStatus(
        id,
        CommissionStatus.rejected,
        actionBy: user?.email ?? 'Admin',
        notes: reason,
      );
      _updateLocalStatus(id, CommissionStatus.rejected);
      AppLogger.info('Commission rejected: $id');
    } catch (e, st) {
      AppLogger.error('Failed to reject commission', error: e, stackTrace: st);
      emit(state.copyWith(error: 'Failed to reject: $e'));
    }
  }

  /// Filter by period
  void filterByPeriod(int month, int year) {
    emit(state.copyWith(filterMonth: month, filterYear: year));
    emit(state.copyWith(filteredCommissions: _applyFilters(state.commissions)));
  }

  /// Filter by status
  void filterByStatus(CommissionStatus? status) {
    emit(state.copyWith(filterStatus: status));
    emit(state.copyWith(filteredCommissions: _applyFilters(state.commissions)));
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  List<CommissionModel> _applyFilters(List<CommissionModel> list) {
    var filtered = list;
    if (state.filterMonth > 0 && state.filterYear > 0) {
      filtered = filtered
          .where(
            (c) =>
                c.periodMonth == state.filterMonth &&
                c.periodYear == state.filterYear,
          )
          .toList();
    }
    if (state.filterStatus != null) {
      filtered = filtered.where((c) => c.status == state.filterStatus).toList();
    }
    return filtered;
  }

  Map<String, double> _calcTotals(List<CommissionModel> list) {
    return {
      'pending': list
          .where(
            (c) =>
                c.status == CommissionStatus.pending ||
                c.status == CommissionStatus.approved,
          )
          .fold(0, (s, c) => s + c.commissionAmount),
      'paid': list
          .where((c) => c.status == CommissionStatus.paid)
          .fold(0, (s, c) => s + c.commissionAmount),
    };
  }

  void _updateLocalStatus(
    String id,
    CommissionStatus status, {
    String? approvedBy,
    String? paidBy,
  }) {
    final updated = state.commissions.map((c) {
      if (c.id != id) return c;
      return c.copyWith(
        status: status,
        approvedBy: approvedBy,
        approvedAt: approvedBy != null ? DateTime.now() : null,
        paidBy: paidBy,
        paidAt: paidBy != null ? DateTime.now() : null,
        updatedAt: DateTime.now(),
      );
    }).toList();

    final totals = _calcTotals(updated);
    emit(
      state.copyWith(
        commissions: updated,
        filteredCommissions: _applyFilters(updated),
        totalPending: totals['pending']!,
        totalPaid: totals['paid']!,
      ),
    );
  }

  void clearError() => emit(state.copyWith(error: null));
}

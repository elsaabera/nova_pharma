import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/prescription_model.dart';
import '../../data/sources/prescription_data_source.dart';

// ── State ────────────────────────────────────────────────────────────────────

class PrescriptionState extends Equatable {
  final List<PrescriptionModel> prescriptions;
  final List<PrescriptionModel> filteredPrescriptions;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final PrescriptionStatus? filterStatus;
  final int pendingCount;

  const PrescriptionState({
    this.prescriptions = const [],
    this.filteredPrescriptions = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.filterStatus,
    this.pendingCount = 0,
  });

  PrescriptionState copyWith({
    List<PrescriptionModel>? prescriptions,
    List<PrescriptionModel>? filteredPrescriptions,
    bool? isLoading,
    String? error,
    String? searchQuery,
    PrescriptionStatus? filterStatus,
    int? pendingCount,
  }) {
    return PrescriptionState(
      prescriptions: prescriptions ?? this.prescriptions,
      filteredPrescriptions:
          filteredPrescriptions ?? this.filteredPrescriptions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      filterStatus: filterStatus ?? this.filterStatus,
      pendingCount: pendingCount ?? this.pendingCount,
    );
  }

  @override
  List<Object?> get props => [
    prescriptions,
    filteredPrescriptions,
    isLoading,
    error,
    searchQuery,
    filterStatus,
    pendingCount,
  ];
}

// ── Cubit ─────────────────────────────────────────────────────────────────────

class PrescriptionCubit extends Cubit<PrescriptionState> {
  final PrescriptionDataSource _dataSource;

  PrescriptionCubit(this._dataSource) : super(const PrescriptionState());

  /// Load all prescriptions
  Future<void> loadPrescriptions({PrescriptionStatus? status}) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final prescriptions = await _dataSource.fetchPrescriptions(
        status: status,
      );
      final pendingCount = prescriptions
          .where((p) => p.status == PrescriptionStatus.pending)
          .length;

      emit(
        state.copyWith(
          prescriptions: prescriptions,
          filteredPrescriptions: _applyFilters(prescriptions),
          isLoading: false,
          pendingCount: pendingCount,
        ),
      );

      AppLogger.info('Loaded ${prescriptions.length} prescriptions');
    } catch (e, st) {
      AppLogger.error('Failed to load prescriptions', error: e, stackTrace: st);
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load prescriptions: $e',
        ),
      );
    }
  }

  /// Load prescriptions for a specific customer
  Future<void> loadForCustomer(String customerId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final prescriptions = await _dataSource.fetchPrescriptionsByCustomer(
        customerId,
      );

      emit(
        state.copyWith(
          prescriptions: prescriptions,
          filteredPrescriptions: _applyFilters(prescriptions),
          isLoading: false,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Failed to load prescriptions', error: e, stackTrace: st);
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load prescriptions: $e',
        ),
      );
    }
  }

  /// Add a new prescription request
  Future<void> addPrescription(PrescriptionModel prescription) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.addPrescription(prescription);
      await loadPrescriptions();

      AppLogger.info('Prescription added: ${prescription.id}');
    } catch (e, st) {
      AppLogger.error('Failed to add prescription', error: e, stackTrace: st);
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to add prescription: $e',
        ),
      );
    }
  }

  /// Approve a prescription (pharmacist/admin)
  Future<void> approvePrescription(String prescriptionId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.approvePrescription(
        prescriptionId,
        user.uid,
        user.email ?? 'Pharmacist',
      );

      // Update local state
      final updated = state.prescriptions.map((p) {
        if (p.id == prescriptionId) {
          return p.copyWith(
            status: PrescriptionStatus.approved,
            approvedBy: user.uid,
            approvedByName: user.email,
            approvalDate: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
        return p;
      }).toList();

      final pendingCount = updated
          .where((p) => p.status == PrescriptionStatus.pending)
          .length;

      emit(
        state.copyWith(
          prescriptions: updated,
          filteredPrescriptions: _applyFilters(updated),
          isLoading: false,
          pendingCount: pendingCount,
        ),
      );

      AppLogger.info('Prescription approved: $prescriptionId');
    } catch (e, st) {
      AppLogger.error(
        'Failed to approve prescription',
        error: e,
        stackTrace: st,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to approve prescription: $e',
        ),
      );
    }
  }

  /// Reject a prescription (pharmacist/admin)
  Future<void> rejectPrescription(String prescriptionId, String reason) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      emit(state.copyWith(isLoading: true, error: null));

      await _dataSource.rejectPrescription(prescriptionId, user.uid, reason);

      // Update local state
      final updated = state.prescriptions.map((p) {
        if (p.id == prescriptionId) {
          return p.copyWith(
            status: PrescriptionStatus.rejected,
            rejectionReason: reason,
            updatedAt: DateTime.now(),
          );
        }
        return p;
      }).toList();

      final pendingCount = updated
          .where((p) => p.status == PrescriptionStatus.pending)
          .length;

      emit(
        state.copyWith(
          prescriptions: updated,
          filteredPrescriptions: _applyFilters(updated),
          isLoading: false,
          pendingCount: pendingCount,
        ),
      );

      AppLogger.info('Prescription rejected: $prescriptionId');
    } catch (e, st) {
      AppLogger.error(
        'Failed to reject prescription',
        error: e,
        stackTrace: st,
      );
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to reject prescription: $e',
        ),
      );
    }
  }

  /// Filter by status
  void filterByStatus(PrescriptionStatus? status) {
    emit(state.copyWith(filterStatus: status));
    emit(
      state.copyWith(filteredPrescriptions: _applyFilters(state.prescriptions)),
    );
  }

  /// Search prescriptions
  void search(String query) {
    emit(state.copyWith(searchQuery: query));
    emit(
      state.copyWith(filteredPrescriptions: _applyFilters(state.prescriptions)),
    );
  }

  List<PrescriptionModel> _applyFilters(List<PrescriptionModel> list) {
    var filtered = list;

    if (state.filterStatus != null) {
      filtered = filtered.where((p) => p.status == state.filterStatus).toList();
    }

    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      filtered = filtered.where((p) {
        return (p.customerName?.toLowerCase().contains(q) ?? false) ||
            p.customerId.toLowerCase().contains(q) ||
            p.prescribedBy.toLowerCase().contains(q) ||
            p.id.toLowerCase().contains(q);
      }).toList();
    }

    return filtered;
  }

  void clearError() => emit(state.copyWith(error: null));
}

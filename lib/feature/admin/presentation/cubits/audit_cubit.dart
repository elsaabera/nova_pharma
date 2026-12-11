import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/audit_log_model.dart';
import '../../../../core/services/audit_service.dart';
import '../../../../core/utils/app_logger.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class AuditState extends Equatable {
  final List<AuditLogModel> logs;
  final List<AuditLogModel> filteredLogs;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final AuditResource? filterResource;
  final AuditAction? filterAction;

  const AuditState({
    this.logs = const [],
    this.filteredLogs = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.filterResource,
    this.filterAction,
  });

  AuditState copyWith({
    List<AuditLogModel>? logs,
    List<AuditLogModel>? filteredLogs,
    bool? isLoading,
    String? error,
    String? searchQuery,
    AuditResource? filterResource,
    AuditAction? filterAction,
  }) {
    return AuditState(
      logs: logs ?? this.logs,
      filteredLogs: filteredLogs ?? this.filteredLogs,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      filterResource: filterResource ?? this.filterResource,
      filterAction: filterAction ?? this.filterAction,
    );
  }

  @override
  List<Object?> get props => [
    logs,
    filteredLogs,
    isLoading,
    error,
    searchQuery,
    filterResource,
    filterAction,
  ];
}

// ── Cubit ─────────────────────────────────────────────────────────────────────

class AuditCubit extends Cubit<AuditState> {
  final AuditService _service;

  AuditCubit(this._service) : super(const AuditState());

  Future<void> loadLogs({int limit = 200}) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final logs = await _service.fetchLogs(limit: limit);
      emit(
        state.copyWith(
          logs: logs,
          filteredLogs: _applyFilters(logs),
          isLoading: false,
        ),
      );
      AppLogger.info('Loaded ${logs.length} audit log entries');
    } catch (e, st) {
      AppLogger.error('Failed to load audit logs', error: e, stackTrace: st);
      emit(
        state.copyWith(
          isLoading: false,
          error: null,
          logs: [],
          filteredLogs: [],
        ),
      );
    }
  }

  void search(String query) {
    emit(state.copyWith(searchQuery: query));
    emit(state.copyWith(filteredLogs: _applyFilters(state.logs)));
  }

  void filterByResource(AuditResource? resource) {
    emit(state.copyWith(filterResource: resource));
    emit(state.copyWith(filteredLogs: _applyFilters(state.logs)));
  }

  void filterByAction(AuditAction? action) {
    emit(state.copyWith(filterAction: action));
    emit(state.copyWith(filteredLogs: _applyFilters(state.logs)));
  }

  List<AuditLogModel> _applyFilters(List<AuditLogModel> logs) {
    var filtered = logs;

    if (state.filterResource != null) {
      filtered = filtered
          .where((l) => l.resource == state.filterResource)
          .toList();
    }
    if (state.filterAction != null) {
      filtered = filtered.where((l) => l.action == state.filterAction).toList();
    }
    if (state.searchQuery.isNotEmpty) {
      final q = state.searchQuery.toLowerCase();
      filtered = filtered.where((l) {
        return l.userEmail.toLowerCase().contains(q) ||
            l.summary.toLowerCase().contains(q) ||
            l.resourceId.toLowerCase().contains(q) ||
            (l.resourceName?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return filtered;
  }

  void clearError() => emit(state.copyWith(error: null));
}

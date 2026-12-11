import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/supplier_model.dart';
import '../../data/sources/supplier_data_source.dart';
import 'supplier_state.dart';

class SupplierCubit extends Cubit<SupplierState> {
  final SupplierDataSource dataSource;

  SupplierCubit(this.dataSource) : super(SupplierState.initial());

  /// Load all suppliers
  Future<void> loadSuppliers() async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading suppliers...');
      final suppliersData = await dataSource.fetchSuppliers();
      final suppliers = suppliersData
          .map((data) => SupplierModel.fromJson(data))
          .toList();

      AppLogger.info('✅ Loaded ${suppliers.length} suppliers');
      emit(
        state.copyWith(
          suppliers: suppliers,
          filteredSuppliers: suppliers,
          isLoading: false,
        ),
      );
    } catch (e, st) {
      AppLogger.error('❌ Error loading suppliers', error: e, stackTrace: st);
      emit(
        state.copyWith(
          suppliers: [],
          filteredSuppliers: [],
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  /// Add new supplier
  Future<void> addSupplier(SupplierModel supplier) async {
    try {
      AppLogger.userAction('Adding supplier: ${supplier.name}');
      await dataSource.addSupplier(supplier);
      await loadSuppliers();
      AppLogger.info('✅ Supplier added successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error adding supplier', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Update supplier
  Future<void> updateSupplier(SupplierModel supplier) async {
    try {
      AppLogger.userAction('Updating supplier: ${supplier.id}');
      await dataSource.updateSupplier(supplier.id, supplier.toJson());
      await loadSuppliers();
      AppLogger.info('✅ Supplier updated successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error updating supplier', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Delete supplier
  Future<void> deleteSupplier(String id) async {
    try {
      AppLogger.userAction('Deleting supplier: $id');
      await dataSource.deleteSupplier(id);
      await loadSuppliers();
      AppLogger.info('✅ Supplier deleted successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error deleting supplier', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Toggle supplier active status
  Future<void> toggleSupplierStatus(String id, bool isActive) async {
    try {
      AppLogger.userAction('Toggling supplier status: $id -> $isActive');
      await dataSource.toggleSupplierStatus(id, isActive);
      await loadSuppliers();
      AppLogger.info('✅ Supplier status updated');
    } catch (e, st) {
      AppLogger.error(
        '❌ Error toggling supplier status',
        error: e,
        stackTrace: st,
      );
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Search suppliers
  void searchSuppliers(String query) {
    AppLogger.debug('Searching suppliers: $query');

    if (query.isEmpty) {
      emit(state.copyWith(searchQuery: '', filteredSuppliers: state.suppliers));
      return;
    }

    final filtered = state.suppliers.where((supplier) {
      return supplier.name.toLowerCase().contains(query.toLowerCase()) ||
          supplier.email.toLowerCase().contains(query.toLowerCase()) ||
          supplier.phone.contains(query);
    }).toList();

    emit(state.copyWith(searchQuery: query, filteredSuppliers: filtered));
  }

  /// Filter by status
  void filterByStatus(bool? activeOnly) {
    AppLogger.debug('Filtering suppliers by status: $activeOnly');

    if (activeOnly == null) {
      emit(
        state.copyWith(
          showActiveOnly: null,
          filteredSuppliers: state.suppliers,
        ),
      );
      return;
    }

    final filtered = state.suppliers
        .where((supplier) => supplier.isActive == activeOnly)
        .toList();

    emit(
      state.copyWith(showActiveOnly: activeOnly, filteredSuppliers: filtered),
    );
  }

  /// Create a new supplier with generated ID
  SupplierModel createNewSupplier({
    required String name,
    required String email,
    required String phone,
    required String address,
    String? taxId,
    String? licenseNumber,
    String? notes,
  }) {
    return SupplierModel(
      id: const Uuid().v4(),
      name: name,
      email: email,
      phone: phone,
      address: address,
      taxId: taxId,
      licenseNumber: licenseNumber,
      isActive: true,
      createdAt: DateTime.now(),
      notes: notes,
    );
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}

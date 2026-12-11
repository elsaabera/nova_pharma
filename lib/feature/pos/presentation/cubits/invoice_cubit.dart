import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:nova_pos/core/services/network_service.dart';
import '../../data/models/invoice_model.dart';
import '../../domain/repositories/invoice_repository.dart';
import 'invoice_state.dart';
import '../../data/sources/local_data_source.dart';
import '../../data/sources/remote_data_source.dart';

class InvoiceCubit extends Cubit<InvoiceState> {
  final InvoiceRepository repository;
  final RemoteDataSource remote;
  final LocalDataSource local;

  InvoiceCubit(this.repository, this.remote, this.local)
    : super(InvoiceState.initial([]));

  Future<void> initializeInvoices() async {
    debugPrint('📱 Starting invoice initialization...');

    try {
      final isOnline = await NetworkService().checkConnection();
      // isOnline verified
      debugPrint('🌐 Connectivity: (Online: $isOnline)');

      if (isOnline) {
        try {
          debugPrint('📡 Fetching invoices from Firestore...');
          final invoices = await remote.fetchInvoices();
          debugPrint('✅ Got ${invoices.length} invoices from Firestore');

          for (var invoice in invoices) {
            await local.saveInvoice({...invoice, 'isSynced': true});
          }
          debugPrint('✅ Saved ${invoices.length} invoices to local storage');

          final unsynced = local.getUnsyncedInvoices();
          debugPrint('🔄 Found ${unsynced.length} unsynced invoices');

          for (var invoice in unsynced) {
            try {
              debugPrint('📤 Uploading invoice ${invoice['id']}...');
              await remote.uploadInvoice(invoice);
              await local.markAsSynced(invoice['id']);
              debugPrint('✅ Synced invoice ${invoice['id']}');
            } catch (e) {
              debugPrint('❌ Sync failed for invoice ${invoice['id']}: $e');
            }
          }
        } catch (e, stackTrace) {
          debugPrint('❌ ERROR fetching invoices from Firestore: $e');
          debugPrint('Stack: $stackTrace');
          // Continue to load from local storage
        }
      } else {
        debugPrint('⚠️ No internet - loading invoices from local storage only');
      }

      debugPrint('📦 Loading invoices from local storage...');
      await loadInvoices();
      debugPrint('✅ Invoice initialization complete');
    } catch (e, stackTrace) {
      debugPrint('❌ CRITICAL ERROR in initializeInvoices: $e');
      debugPrint('Stack: $stackTrace');
      emit(InvoiceState.initial([]));
    }
  }

  Future<void> loadInvoices() async {
    try {
      debugPrint('📋 Loading all invoices from repository...');
      final invoices = await repository.fetchAllInvoices();
      debugPrint('✅ Loaded ${invoices.length} invoices from repository');
      emit(state.copyWith(allInvoices: invoices, filteredInvoices: invoices));
    } catch (e, stackTrace) {
      debugPrint('❌ ERROR loading invoices: $e');
      debugPrint('Stack: $stackTrace');
      emit(state.copyWith(allInvoices: [], filteredInvoices: []));
    }
  }

  Future<void> syncInvoices() async {
    await repository.syncInvoices();
    loadInvoices();
  }

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
    _applyFilters();
  }

  void updateSortBy(String sortBy) {
    emit(state.copyWith(sortBy: sortBy));
    _applyFilters();
  }

  Future<void> refreshApp() async {
    emit(InvoiceState.initial([]));
    await initializeInvoices();
  }

  void selectInvoice(InvoiceModel? invoice) {
    emit(state.copyWith(selectedInvoice: invoice));
  }

  void _applyFilters() {
    List<InvoiceModel> temp = List.from(state.allInvoices);

    if (state.searchQuery.isNotEmpty) {
      temp = temp.where((inv) {
        return inv.id.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
            inv.products.any(
              (p) => p.name.toLowerCase().contains(
                state.searchQuery.toLowerCase(),
              ),
            );
      }).toList();
    }

    switch (state.sortBy) {
      case 'Date Asc':
        temp.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Date Desc':
        temp.sort((a, b) => b.date.compareTo(a.date));
        break;
      case 'Total Asc':
        temp.sort((a, b) => a.total.compareTo(b.total));
        break;
      case 'Total Desc':
        temp.sort((a, b) => b.total.compareTo(a.total));
        break;
    }

    emit(state.copyWith(filteredInvoices: temp));
  }
}

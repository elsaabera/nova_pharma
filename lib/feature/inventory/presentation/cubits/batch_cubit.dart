import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/batch_model.dart';
import '../../data/sources/batch_data_source.dart';
import 'batch_state.dart';

class BatchCubit extends Cubit<BatchState> {
  final BatchDataSource dataSource;

  BatchCubit(this.dataSource) : super(BatchState.initial());

  /// Load all batches
  Future<void> loadBatches() async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading batches...');
      final batchesData = await dataSource.fetchBatches();
      final batches = batchesData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      AppLogger.info('✅ Loaded ${batches.length} batches');
      emit(
        state.copyWith(
          batches: batches,
          filteredBatches: batches,
          isLoading: false,
        ),
      );

      // Auto-load alerts
      await _loadAlerts();
    } catch (e, st) {
      AppLogger.error('❌ Error loading batches', error: e, stackTrace: st);
      emit(
        state.copyWith(
          batches: [],
          filteredBatches: [],
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  /// Load batches for specific product
  Future<void> loadBatchesForProduct(String barcode) async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading batches for product: $barcode');
      final batchesData = await dataSource.fetchBatchesByProduct(barcode);
      final batches = batchesData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      AppLogger.info('✅ Loaded ${batches.length} batches for $barcode');
      emit(
        state.copyWith(
          batches: batches,
          filteredBatches: batches,
          selectedProductBarcode: barcode,
          isLoading: false,
        ),
      );
    } catch (e, st) {
      AppLogger.error(
        '❌ Error loading batches for product',
        error: e,
        stackTrace: st,
      );
      emit(
        state.copyWith(
          batches: [],
          filteredBatches: [],
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  /// Load expired and near-expiry alerts
  Future<void> _loadAlerts() async {
    try {
      AppLogger.info('Loading expiry alerts...');

      final expiredData = await dataSource.fetchExpiredBatches();
      final expiredBatches = expiredData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      final nearExpiryData = await dataSource.fetchNearExpiryBatches(days: 30);
      final nearExpiryBatches = nearExpiryData
          .map((data) => BatchModel.fromJson(data))
          .toList();

      AppLogger.warning(
        '⚠️ Found ${expiredBatches.length} expired and ${nearExpiryBatches.length} near-expiry batches',
      );

      emit(
        state.copyWith(
          expiredBatches: expiredBatches,
          nearExpiryBatches: nearExpiryBatches,
        ),
      );
    } catch (e, st) {
      AppLogger.error('❌ Error loading alerts', error: e, stackTrace: st);
    }
  }

  /// Add new batch
  Future<void> addBatch(BatchModel batch) async {
    try {
      AppLogger.userAction('Adding batch: ${batch.batchNumber}');
      await dataSource.addBatch(batch);
      await loadBatches();
      AppLogger.info('✅ Batch added successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error adding batch', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Update batch
  Future<void> updateBatch(BatchModel batch) async {
    try {
      AppLogger.userAction('Updating batch: ${batch.id}');
      await dataSource.updateBatch(batch.id, batch.toJson());
      await loadBatches();
      AppLogger.info('✅ Batch updated successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error updating batch', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Update batch quantity (for sales or adjustments)
  Future<void> updateBatchQuantity(String batchId, int quantityChange) async {
    try {
      AppLogger.userAction(
        'Updating batch quantity: $batchId by $quantityChange',
      );
      await dataSource.updateBatchQuantity(batchId, quantityChange);
      await loadBatches();
      AppLogger.info('✅ Batch quantity updated');
    } catch (e, st) {
      AppLogger.error(
        '❌ Error updating batch quantity',
        error: e,
        stackTrace: st,
      );
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Deactivate batch (mark as inactive)
  Future<void> deactivateBatch(String batchId) async {
    try {
      AppLogger.userAction('Deactivating batch: $batchId');
      await dataSource.deactivateBatch(batchId);
      await loadBatches();
      AppLogger.info('✅ Batch deactivated');
    } catch (e, st) {
      AppLogger.error('❌ Error deactivating batch', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Get batch summary for product
  Future<Map<String, dynamic>?> getBatchSummary(String barcode) async {
    try {
      AppLogger.info('Getting batch summary for: $barcode');
      final summary = await dataSource.getBatchSummaryByProduct(barcode);
      AppLogger.info('✅ Got batch summary');
      return summary;
    } catch (e, st) {
      AppLogger.error(
        '❌ Error getting batch summary',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  /// Get oldest batch for FIFO selection
  Future<BatchModel?> getOldestBatch(String barcode) async {
    try {
      AppLogger.info('Getting oldest batch for: $barcode');
      final batchData = await dataSource.getOldestBatchForProduct(barcode);

      if (batchData == null) {
        AppLogger.warning('No active batches found for: $barcode');
        return null;
      }

      return BatchModel.fromJson(batchData);
    } catch (e, st) {
      AppLogger.error('❌ Error getting oldest batch', error: e, stackTrace: st);
      return null;
    }
  }

  /// Filter batches by expiry status
  void filterByExpiryStatus(String? filter) {
    AppLogger.debug('Filtering batches by expiry: $filter');

    List<BatchModel> filtered;

    switch (filter) {
      case 'expired':
        filtered = state.batches.where((b) => b.isExpired).toList();
        break;
      case 'nearExpiry':
        filtered = state.batches.where((b) => b.isNearExpiry).toList();
        break;
      case 'good':
        filtered = state.batches
            .where((b) => !b.isExpired && !b.isNearExpiry)
            .toList();
        break;
      default:
        filtered = state.batches;
    }

    emit(state.copyWith(filteredBatches: filtered, expiryFilter: filter));
  }

  /// Search batches by batch number or product barcode
  void searchBatches(String query) {
    AppLogger.debug('Searching batches: $query');

    if (query.isEmpty) {
      emit(state.copyWith(searchQuery: '', filteredBatches: state.batches));
      return;
    }

    final filtered = state.batches.where((batch) {
      return batch.batchNumber.toLowerCase().contains(query.toLowerCase()) ||
          batch.productBarcode.toLowerCase().contains(query.toLowerCase());
    }).toList();

    emit(state.copyWith(searchQuery: query, filteredBatches: filtered));
  }

  /// Create a new batch with generated ID
  BatchModel createNewBatch({
    required String productBarcode,
    required String batchNumber,
    required DateTime expiryDate,
    required int quantity,
    required double costPrice,
    DateTime? manufactureDate,
    String? supplierId,
    String? purchaseOrderId,
    String? notes,
  }) {
    return BatchModel(
      id: const Uuid().v4(),
      productBarcode: productBarcode,
      batchNumber: batchNumber,
      expiryDate: expiryDate,
      quantity: quantity,
      costPrice: costPrice,
      manufactureDate: manufactureDate,
      supplierId: supplierId,
      receivedDate: DateTime.now(),
      purchaseOrderId: purchaseOrderId,
      isActive: true,
      notes: notes,
    );
  }

  /// Get alert counts
  int get expiredCount => state.expiredBatches.length;
  int get nearExpiryCount => state.nearExpiryBatches.length;
  int get totalAlerts => expiredCount + nearExpiryCount;

  /// Refresh alerts (can be called periodically)
  Future<void> refreshAlerts() async {
    await _loadAlerts();
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}

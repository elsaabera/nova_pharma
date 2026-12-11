import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:nova_pos/core/services/network_service.dart';
import 'package:nova_pos/feature/pos/data/models/invoice_model.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../sources/local_data_source.dart';
import '../sources/remote_data_source.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final LocalDataSource local;
  final RemoteDataSource remote;

  InvoiceRepositoryImpl(this.local, this.remote);

  /// Clamps each item's quantity to the available cloud stock.
  /// Items left with zero quantity are dropped.
  /// Returns the adjusted items and whether any conflict was resolved.
  /// Pure function - unit tested in test/invoice_sync_test.dart
  static ({List<Map<String, dynamic>> items, bool hadConflict})
  resolveStockConflicts(
    List<Map<String, dynamic>> products,
    Map<String, int> availableStock,
  ) {
    var hadConflict = false;
    final resolved = <Map<String, dynamic>>[];

    for (final p in products) {
      final barcode = p['barcode'] as String? ?? '';
      final qty = (p['quantity'] as num?)?.toInt() ?? 0;
      final available = availableStock[barcode] ?? 0;
      final newQty = qty > available ? (available > 0 ? available : 0) : qty;

      if (newQty != qty) hadConflict = true;
      if (newQty > 0) {
        resolved.add({...p, 'quantity': newQty});
      } else {
        hadConflict = true;
      }
    }

    return (items: resolved, hadConflict: hadConflict);
  }

  @override
  Future<void> addInvoice(InvoiceModel invoice) async {
    print('💾 Repository: Adding invoice ${invoice.id}...');
    final json = invoice.toJson();
    final isOnline = await NetworkService().checkConnection();
    print('🌐 Connectivity: isOnline=$isOnline');

    json['isSynced'] = false;
    await local.saveInvoice(json);
    print('✅ Repository: Saved invoice ${invoice.id} to local storage');

    // reduce stock locally
    for (var product in invoice.products) {
      final localProd = await local.getProductByBarcode(product.barcode);
      if (localProd != null) {
        final updatedStock = (localProd['stock'] ?? 0) - product.quantity;
        await local.updateProduct(product.barcode, {
          ...localProd,
          'stock': updatedStock < 0 ? 0 : updatedStock,
        });
      }
    }
    print(
      '✅ Repository: Updated stock for ${invoice.products.length} products',
    );

    // try to sync immediately if online
    if (isOnline) {
      try {
        print('📤 Repository: Uploading invoice ${invoice.id} to Firestore...');
        await remote.uploadInvoice(json);
        print('✅ Repository: Invoice uploaded to Firestore');

        for (var product in invoice.products) {
          await remote.updateProductStock(product.barcode, product.quantity);
        }
        await local.markAsSynced(json['id']);
        print('✅ Repository: Invoice ${invoice.id} marked as synced');
      } catch (e, stackTrace) {
        print('❌ Repository: Firestore sync failed, will retry later: $e');
        print('Stack: $stackTrace');
      }
    } else {
      print('📴 Repository: Offline - invoice will sync when back online');
    }
  }

  @override
  Future<List<InvoiceModel>> fetchAllInvoices() async {
    print('📋 Repository: Fetching all invoices...');
    final isOnline = await NetworkService().checkConnection();
    print('🌐 Connectivity: isOnline=$isOnline');

    if (isOnline) {
      try {
        print('📡 Repository: Fetching from Firestore...');
        final cloudInvoices = await remote.fetchInvoices();
        print(
          '✅ Repository: Got ${cloudInvoices.length} invoices from Firestore',
        );

        for (var invoice in cloudInvoices) {
          // Don't resurrect invoices flagged for remote deletion
          final existing = local.getInvoice(invoice['id'] ?? '');
          if (existing != null && existing['deleted'] == true) continue;

          await local.saveInvoice({...invoice, 'isSynced': true});
        }
        print('✅ Repository: Saved ${cloudInvoices.length} invoices to local');
      } catch (e, stackTrace) {
        print('❌ Repository: Failed to fetch cloud invoices: $e');
        print('Stack: $stackTrace');
      }
    }

    try {
      print('📦 Repository: Loading invoices from local storage...');
      final raw = local.getInvoices();
      print('✅ Repository: Found ${raw.length} invoices in local storage');

      final parsed = raw.map((json) {
        try {
          return InvoiceModel.fromJson(json);
        } catch (e) {
          print('❌ Repository: Failed to parse invoice: $e');
          print('Invoice data: $json');
          rethrow;
        }
      }).toList()..sort((a, b) => b.date.compareTo(a.date));

      print('✅ Repository: Successfully parsed ${parsed.length} invoices');
      return parsed;
    } catch (e, stackTrace) {
      print('❌ Repository: CRITICAL ERROR in fetchAllInvoices: $e');
      print('Stack: $stackTrace');
      return [];
    }
  }

  @override
  Future<void> syncInvoices() async {
    final isOnline = await NetworkService().checkConnection();
    if (!isOnline) {
      print('No internet connection. Sync postponed.');
      return;
    }

    final unsynced = local.getUnsyncedInvoices();
    unsynced.sort((a, b) => (a['date'] ?? '').compareTo(b['date'] ?? ''));

    // 1) Process pending remote deletes first so they don't get re-uploaded
    for (final invoice in unsynced.where((i) => i['deleted'] == true)) {
      try {
        await remote.deleteInvoice(invoice['id']);
        await local.deleteInvoice(invoice['id']);
        print('🗑️ Pending delete synced: ${invoice['id']}');
      } catch (e) {
        print('❌ Failed to sync delete for ${invoice['id']}: $e');
      }
    }

    // 2) Upload new/unsynced invoices with stock conflict resolution
    final pendingUploads = unsynced.where((i) => i['deleted'] != true).toList();

    for (final invoice in pendingUploads) {
      try {
        // Fetch current cloud stock for every product in the invoice
        final availableStock = <String, int>{};
        for (final product in invoice['products'] as List? ?? []) {
          final barcode = product['barcode'] as String? ?? '';
          if (barcode.isEmpty || availableStock.containsKey(barcode)) continue;

          try {
            final doc = await remote.firestore
                .collection('products')
                .doc(barcode)
                .get();
            availableStock[barcode] = doc.exists
                ? ((doc.data()?['stock'] as num?)?.toInt() ?? 0)
                : 0;
          } catch (e) {
            print('⚠️ Error checking stock for $barcode: $e');
            availableStock[barcode] = 0;
          }
        }

        final products = (invoice['products'] as List? ?? [])
            .whereType<Map>()
            .map((p) => Map<String, dynamic>.from(p))
            .toList();

        final result = resolveStockConflicts(products, availableStock);

        if (result.items.isEmpty) {
          // Everything out of stock - record locally that sync was skipped
          // so it doesn't retry forever, but keep the audit trail
          await local.updateInvoice(invoice['id'], {
            'isSynced': true,
            'stockConflict': 'skipped_all_items_out_of_stock',
          });
          print('⚠️ Invoice ${invoice['id']} skipped: all items out of stock');
          continue;
        }

        invoice['products'] = result.items;
        invoice['total'] = result.items.fold<double>(
          0.0,
          (sum, p) =>
              sum + ((p['price'] as num?)?.toDouble() ?? 0) *
                  ((p['quantity'] as num?)?.toInt() ?? 0),
        );
        if (result.hadConflict) {
          invoice['stockConflict'] = 'adjusted';
          print(
            '⚠️ Invoice ${invoice['id']} had stock conflicts - quantities adjusted',
          );
        }

        await remote.uploadInvoice(invoice);
        await local.markAsSynced(invoice['id']);
        if (result.hadConflict) {
          await local.updateInvoice(invoice['id'], {
            'stockConflict': 'adjusted',
          });
        }

        // Decrement cloud stock atomically per item
        for (final product in result.items) {
          final ok = await remote.updateProductStock(
            product['barcode'],
            product['quantity'],
          );
          if (!ok) {
            print(
              '⚠️ Stock decrement failed for ${product['barcode']} '
              '(insufficient stock or missing product)',
            );
          }
        }

        print('✅ Invoice ${invoice['id']} synced with concurrency safety.');
      } catch (e) {
        print('❌ Sync failure for invoice ${invoice['id']}: $e');
      }
    }
  }

  // 🔹 Admin: delete invoice
  @override
  Future<void> deleteInvoice(String id) async {
    final isOnline = await NetworkService().checkConnection();

    if (isOnline) {
      try {
        await remote.deleteInvoice(id);
        await local.deleteInvoice(id);
        print('🗑️ Invoice $id deleted');
        return;
      } catch (e) {
        print('⚠️ Remote delete failed, will retry on next sync: $e');
      }
    }

    // Keep the local copy flagged so sync retries the remote delete
    // instead of re-uploading the invoice
    await local.markForRemoteDelete(id);
    print('🗑️ Invoice $id marked for remote deletion');
  }

  // 🔹 Admin: update invoice
  @override
  Future<void> updateInvoice(InvoiceModel invoice) async {
    final json = invoice.toJson();
    await local.updateInvoice(invoice.id, json);

    final isOnline = await NetworkService().checkConnection();
    if (isOnline) {
      try {
        await remote.updateInvoice(invoice.id, json);
        await local.markAsSynced(invoice.id);
        print('✏️ Invoice ${invoice.id} updated in Firestore');
      } catch (e) {
        print('⚠️ Failed to update Firestore, will retry later: $e');
      }
    }
  }
}

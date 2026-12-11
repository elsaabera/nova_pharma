import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/branch_service.dart';
import '../../../../core/utils/app_logger.dart';

class RemoteDataSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final BranchService _branchService = BranchService();

  // ===== INVOICES =====

  Future<void> uploadInvoice(Map<String, dynamic> invoice) async {
    // Automatically tag invoice with current branch
    final branchId = _branchService.currentBranchId;
    if (branchId != null && !invoice.containsKey('branchId')) {
      invoice['branchId'] = branchId;
    }
    await firestore.collection('invoices').doc(invoice['id']).set(invoice);
  }

  Future<List<Map<String, dynamic>>> fetchInvoices({String? branchId}) async {
    try {
      AppLogger.info('📡 Fetching invoices from Firestore...');

      // Determine which branchId to filter by
      final filterBranchId = branchId ?? _branchService.currentBranchId;

      Query query = firestore.collection('invoices');

      // Apply branch filter if set
      if (filterBranchId != null) {
        AppLogger.info('🔀 Filtering invoices by branchId: $filterBranchId');
        query = query.where('branchId', isEqualTo: filterBranchId);
      }

      final snapshot = await query.get();
      AppLogger.info(
        '✅ Fetched ${snapshot.docs.length} invoices from Firestore',
      );

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      AppLogger.error('❌ Error fetching invoices', error: e);
      rethrow;
    }
  }

  Future<void> updateInvoice(
    String id,
    Map<String, dynamic> updatedData,
  ) async {
    await firestore.collection('invoices').doc(id).update(updatedData);
  }

  Future<void> deleteInvoice(String id) async {
    await firestore.collection('invoices').doc(id).delete();
  }

  // ===== PRODUCTS =====

  Future<List<Map<String, dynamic>>> fetchProducts({String? branchId}) async {
    try {
      AppLogger.info('📡 Fetching products from Firestore...');

      // Determine which branchId to filter by
      final filterBranchId = branchId ?? _branchService.currentBranchId;

      Query query = firestore.collection('products');

      // Apply branch filter if set
      if (filterBranchId != null) {
        AppLogger.info('🔀 Filtering products by branchId: $filterBranchId');
        query = query.where('branchId', isEqualTo: filterBranchId);
      }

      final snapshot = await query.get();
      AppLogger.info('✅ Fetched ${snapshot.docs.length} products');

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['barcode'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      AppLogger.error('❌ Error fetching products', error: e);
      rethrow;
    }
  }

  Future<void> addProduct(Map<String, dynamic> product) async {
    // Automatically tag product with current branch
    final branchId = _branchService.currentBranchId;
    if (branchId != null && !product.containsKey('branchId')) {
      product['branchId'] = branchId;
    }
    await firestore.collection('products').doc(product['barcode']).set(product);
  }

  Future<void> updateProduct(
    String barcode,
    Map<String, dynamic> updatedData,
  ) async {
    await firestore.collection('products').doc(barcode).update(updatedData);
  }

  Future<void> deleteProduct(String barcode) async {
    await firestore.collection('products').doc(barcode).delete();
  }

  /// Atomically decrement product stock. Uses a Firestore transaction so
  /// concurrent sales on multiple terminals can't lose stock updates.
  /// Returns true if the stock was decremented, false if insufficient stock
  /// or the product doesn't exist.
  Future<bool> updateProductStock(String barcode, int change) async {
    final ref = firestore.collection('products').doc(barcode);

    return firestore.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) return false;

      final stock = (snapshot.data()?['stock'] as num?)?.toInt() ?? 0;
      if (change > stock) return false;

      transaction.update(ref, {'stock': stock - change});
      return true;
    });
  }
}

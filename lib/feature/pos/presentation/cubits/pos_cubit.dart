// 📁 pos_cubit.dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nova_pos/core/services/network_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/widgets/toast_helper.dart';
import 'package:nova_pos/feature/pos/data/models/invoice_model.dart';
import 'package:synchronized/synchronized.dart';
import '../../data/models/product_model.dart';
import '../../data/models/tab_data.dart';
import '../../data/sources/local_data_source.dart';
import '../../data/sources/remote_data_source.dart';
import '../../domain/repositories/invoice_repository.dart';
import 'pos_state.dart';

class PosCubit extends Cubit<PosState> {
  final InvoiceRepository invoiceRepository;
  final RemoteDataSource remote;
  final LocalDataSource local;
  final Lock _checkoutLock = Lock();
  StreamSubscription<bool>? _syncSubscription;

  PosCubit(this.invoiceRepository, this.remote, this.local)
      : super(PosState.initial());

  Future<void> initializeProducts() async {
    emit(state.copyWith(loadingProducts: true));
    debugPrint('📱 Starting product initialization...');

    try {
      final isOnline = await NetworkService().checkConnection();
      debugPrint('🌐 Connectivity check: (Online: $isOnline)');

      if (isOnline) {
        try {
          debugPrint('🔄 Fetching products from Firestore...');
          final products = await remote.fetchProducts();
          debugPrint('✅ Got ${products.length} products from Firestore');

          if (products.isNotEmpty) {
            for (var product in products) {
              await local.updateProduct(product['barcode'], product);
            }
            debugPrint('✅ All products saved to local storage');
          } else {
            debugPrint('⚠️ No products found in Firestore');
          }
        } catch (e, stackTrace) {
          debugPrint('❌ Failed to fetch products from Firestore: $e');
          debugPrint('Stack: $stackTrace');
          // Don't rethrow, continue to load from local storage
        }
      } else {
        debugPrint(
          '⚠️ No internet connection - will load from local storage only',
        );
      }

      final localProducts = local.getProducts();
      debugPrint(
        '📦 Loaded ${localProducts.length} products from local storage',
      );

      if (localProducts.isEmpty) {
        debugPrint('⚠️ WARNING: No products available!');
        debugPrint('💡 Add products via the Inventory page');
      }

      final parsed = localProducts
          .map((p) => ProductModel.fromJson(p))
          .toList();
      emit(state.copyWith(products: parsed, loadingProducts: false));
    } catch (e, stackTrace) {
      debugPrint('❌ CRITICAL ERROR in initializeProducts: $e');
      debugPrint('Stack: $stackTrace');
      emit(state.copyWith(products: [], loadingProducts: false));
    }
  }

  void addNewTab() {
    final newTabs = List<TabData>.from(state.tabs)..add(TabData());
    emit(state.copyWith(tabs: newTabs, activeTabIndex: newTabs.length - 1));
  }

  void removeTab(int index) {
    if (state.tabs.length == 1) return;
    final newTabs = List<TabData>.from(state.tabs)..removeAt(index);
    final newActive = state.activeTabIndex >= newTabs.length
        ? newTabs.length - 1
        : state.activeTabIndex;
    emit(state.copyWith(tabs: newTabs, activeTabIndex: newActive));
  }

  void switchTab(int index) {
    emit(state.copyWith(activeTabIndex: index));
  }

  void updateSearchQuery(int tabIndex, String query) {
    final updatedTabs = List<TabData>.from(state.tabs);
    updatedTabs[tabIndex] = updatedTabs[tabIndex].copyWith(searchQuery: query);
    emit(state.copyWith(tabs: updatedTabs));
  }

  void addToCart(
    int tabIndex,
    Map<String, dynamic> product,
    BuildContext context,
  ) {
    final tabs = List<TabData>.from(state.tabs);
    final cart = List<Map<String, dynamic>>.from(tabs[tabIndex].cartItems);

    final totalQtyInAllTabs = tabs.fold<int>(
      0,
      (sum, tab) =>
          sum +
          tab.cartItems
              .where((item) => item['barcode'] == product['barcode'])
              .fold(0, (s, i) => s + (i['quantity'] as int)),
    );

    final stock = product['stock'] ?? 0;
    final barcode = product['barcode'] ?? '';

    final index = cart.indexWhere(
      (item) => item['barcode'] == barcode,
    );
    if (totalQtyInAllTabs < stock) {
      if (index != -1) {
        cart[index]['quantity'] += 1;
      } else {
        cart.add({...product, 'quantity': 1});
      }
      tabs[tabIndex] = tabs[tabIndex].copyWith(cartItems: cart);
      emit(state.copyWith(tabs: tabs));
    } else {
      motionSnackBarError(
        context,
        "🚩 Cannot add more. Stock exceeded for $barcode",
      );
    }
  }

  /// Scans a barcode or SKU and directly adds matching product to the active cart.
  /// Returns true if product was found and added.
  bool scanBarcode(
    int tabIndex,
    String barcode,
    BuildContext context,
  ) {
    final cleanBarcode = barcode.trim().toLowerCase();
    if (cleanBarcode.isEmpty) return false;

    // Search by exact barcode or SKU
    final product = state.products.cast<ProductModel?>().firstWhere(
      (p) =>
          p != null &&
          (p.barcode.toLowerCase() == cleanBarcode ||
              (p.sku != null && p.sku!.toLowerCase() == cleanBarcode)),
      orElse: () => null,
    );

    if (product != null) {
      if (product.stock <= 0) {
        motionSnackBarError(context, "❌ '${product.name}' is out of stock!");
        return false;
      }
      addToCart(tabIndex, product.toJson(), context);
      motionSnackBarSuccess(context, "📦 Added to Cart: ${product.name}");
      return true;
    } else {
      motionSnackBarError(context, "🔍 Barcode not found: $barcode");
      return false;
    }
  }

  /// Delegates to the repository's sync engine (handles pending deletes and
  /// stock conflict resolution). Previously this was a duplicate code path
  /// with no conflict handling.
  Future<void> syncUnsyncedInvoices() async {
    final isOnline = await NetworkService().checkConnection();
    if (!isOnline) return;

    await invoiceRepository.syncInvoices();
  }

  void startSyncListener() {
    _syncSubscription?.cancel();
    _syncSubscription = NetworkService().onConnectivityChanged.listen((isOnline) async {
      if (isOnline) {
        debugPrint('🌐 Internet reconnected. Trying to sync...');
        await syncUnsyncedInvoices();
      }
    });
  }

  void increaseQuantity(int tabIndex, String barcode, BuildContext context) {
    final tabs = List<TabData>.from(state.tabs);
    final cart = List<Map<String, dynamic>>.from(tabs[tabIndex].cartItems);
    final index = cart.indexWhere((item) => item['barcode'] == barcode);

    if (index != -1) {
      final product = cart[index];
      final stock = product['stock'] ?? 0;

      final totalQtyInAllTabs = tabs.fold<int>(
        0,
        (sum, tab) =>
            sum +
            tab.cartItems
                .where((item) => item['barcode'] == barcode)
                .fold(0, (s, i) => s + (i['quantity'] as int)),
      );

      if (totalQtyInAllTabs < stock) {
        cart[index]['quantity'] += 1;
        tabs[tabIndex] = tabs[tabIndex].copyWith(cartItems: cart);
        emit(state.copyWith(tabs: tabs));
      } else {
        motionSnackBarError(
          context,
          "🚩 Cannot increase. Stock exceeded for $barcode",
        );
      }
    }
  }

  void decreaseQuantity(int tabIndex, String barcode) {
    final tabs = List<TabData>.from(state.tabs);
    final cart = List<Map<String, dynamic>>.from(tabs[tabIndex].cartItems);
    final index = cart.indexWhere((item) => item['barcode'] == barcode);
    if (index != -1) {
      if (cart[index]['quantity'] > 1) {
        cart[index]['quantity'] -= 1;
      } else {
        cart.removeAt(index);
      }
      tabs[tabIndex] = tabs[tabIndex].copyWith(cartItems: cart);
      emit(state.copyWith(tabs: tabs));
    }
  }

  void removeFromCart(int tabIndex, String barcode) {
    final tabs = List<TabData>.from(state.tabs);
    final cart = List<Map<String, dynamic>>.from(tabs[tabIndex].cartItems)
      ..removeWhere((item) => item['barcode'] == barcode);
    tabs[tabIndex] = tabs[tabIndex].copyWith(cartItems: cart);
    emit(state.copyWith(tabs: tabs));
  }

  double getTotal(int tabIndex) {
    final subtotal = getSubtotal(tabIndex);
    final discountAmount = state.tabs[tabIndex].discountAmount;
    final total = subtotal - discountAmount;
    return total > 0 ? total : 0.0;
  }

  double getSubtotal(int tabIndex) {
    return state.tabs[tabIndex].cartItems.fold(
      0.0,
      (sum, item) => sum + (item['price'] * item['quantity']),
    );
  }

  void applyDiscount(int tabIndex, dynamic discount, double discountAmount) {
    final updatedTabs = [...state.tabs];
    updatedTabs[tabIndex] = updatedTabs[tabIndex].copyWith(
      appliedDiscount: discount,
      discountAmount: discountAmount,
    );
    emit(state.copyWith(tabs: updatedTabs));
    debugPrint('💰 Discount applied: \$${discountAmount.toStringAsFixed(2)}');
  }

  void removeDiscount(int tabIndex) {
    final updatedTabs = [...state.tabs];
    updatedTabs[tabIndex] = updatedTabs[tabIndex].copyWith(clearDiscount: true);
    emit(state.copyWith(tabs: updatedTabs));
    debugPrint('🗑️ Discount removed');
  }

  void clearCart(int tabIndex) {
    final updatedTabs = [...state.tabs];
    updatedTabs[tabIndex] = updatedTabs[tabIndex].copyWith(cartItems: []);
    emit(state.copyWith(tabs: updatedTabs));
  }

  Future<void> checkout(int tabIndex, BuildContext context) async {
    await _checkoutLock.synchronized(() async {
      try {
        final cartItems = state.tabs[tabIndex].cartItems;

        if (cartItems.isEmpty) {
          if (context.mounted) {
            motionSnackBarError(context, "Tab $tabIndex: Cart is empty.");
          }
          return;
        }

        final discountAmount = state.tabs[tabIndex].discountAmount;
        final currentUser = FirebaseAuth.instance.currentUser;

        final invoice = InvoiceModel(
          id: 'INV-${DateTime.now().millisecondsSinceEpoch}-$tabIndex',
          date: DateTime.now(),
          products: cartItems.map((e) => ProductModel.fromJson(e)).toList(),
          total: getTotal(tabIndex),
          subtotal: getSubtotal(tabIndex),
          discount: discountAmount > 0 ? discountAmount : null,
          discountType: discountAmount > 0 ? 'fixed' : null,
          employeeId: currentUser?.uid,
        );

        final isOnline = await NetworkService().checkConnection();

        await invoiceRepository.addInvoice(invoice);
        clearCart(tabIndex);

        if (!context.mounted) return;

        if (isOnline) {
          await invoiceRepository.syncInvoices();
          motionSnackBarSuccess(context, "Checkout synced successfully ✅");
        } else {
          motionSnackBarSuccess(
            context,
            "Checkout saved offline. Will sync later 📴",
          );
        }

        initializeProducts();
        await invoiceRepository.fetchAllInvoices();
      } catch (e, s) {
        if (context.mounted) {
          motionSnackBarError(context, "Checkout failed ❌: $e");
        }
        debugPrint('Tab $tabIndex: Invoice failed. $e\n$s');
      }
    });
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await local.updateProduct(product.barcode, product.toJson());
      await remote.addProduct(product.toJson());
      await initializeProducts();
    } catch (e) {
      debugPrint("❌ Failed to add product: $e");
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    try {
      await local.updateProduct(product.barcode, product.toJson());
      await remote.updateProduct(product.barcode, product.toJson());
      await initializeProducts();
    } catch (e) {
      debugPrint("❌ Failed to update product: $e");
    }
  }

  Future<void> removeProduct(ProductModel product) async {
    try {
      await local.deleteProduct(product.barcode);
      await remote.deleteProduct(product.barcode);
      await initializeProducts();
    } catch (e) {
      debugPrint("❌ Failed to delete product: $e");
    }
  }

  @override
  Future<void> close() {
    _syncSubscription?.cancel();
    return super.close();
  }
}

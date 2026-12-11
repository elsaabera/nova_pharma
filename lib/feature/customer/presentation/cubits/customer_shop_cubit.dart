import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../pos/data/models/product_model.dart';
import '../../../pos/data/sources/remote_data_source.dart';
import '../../data/models/order_model.dart';
import 'customer_shop_state.dart';

class CustomerShopCubit extends Cubit<CustomerShopState> {
  final RemoteDataSource remoteDataSource;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CustomerShopCubit(this.remoteDataSource) : super(CustomerShopState.initial());

  Future<void> loadProducts() async {
    emit(state.copyWith(isLoading: true));

    try {
      debugPrint('📱 Customer: Loading products...');
      final productsData = await remoteDataSource.fetchProducts();
      final products = productsData
          .map((data) => ProductModel.fromJson(data))
          .toList();

      // Only show products with stock > 0
      final availableProducts = products.where((p) => p.stock > 0).toList();

      debugPrint(
        '✅ Customer: Loaded ${availableProducts.length} available products',
      );
      emit(
        state.copyWith(
          products: availableProducts,
          filteredProducts: availableProducts,
          isLoading: false,
        ),
      );
    } catch (e) {
      debugPrint('❌ Customer: Error loading products: $e');
      emit(
        state.copyWith(products: [], filteredProducts: [], isLoading: false),
      );
    }
  }

  void searchProducts(String query) {
    final filtered = state.products.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
          product.barcode.toLowerCase().contains(query.toLowerCase());
    }).toList();

    emit(state.copyWith(searchQuery: query, filteredProducts: filtered));
  }

  void addToCart(ProductModel product) {
    final cart = List<OrderItem>.from(state.cart);
    final existingIndex = cart.indexWhere(
      (item) => item.barcode == product.barcode,
    );

    if (existingIndex != -1) {
      // Increase quantity
      final existing = cart[existingIndex];
      cart[existingIndex] = OrderItem(
        barcode: existing.barcode,
        name: existing.name,
        price: existing.price,
        quantity: existing.quantity + 1,
        imageUrl: existing.imageUrl,
      );
    } else {
      // Add new item
      cart.add(OrderItem.fromProduct(product, 1));
    }

    emit(state.copyWith(cart: cart));
  }

  void removeFromCart(String barcode) {
    final cart = List<OrderItem>.from(state.cart);
    cart.removeWhere((item) => item.barcode == barcode);
    emit(state.copyWith(cart: cart));
  }

  void updateQuantity(String barcode, int quantity) {
    if (quantity <= 0) {
      removeFromCart(barcode);
      return;
    }

    final cart = List<OrderItem>.from(state.cart);
    final index = cart.indexWhere((item) => item.barcode == barcode);

    if (index != -1) {
      final item = cart[index];
      cart[index] = OrderItem(
        barcode: item.barcode,
        name: item.name,
        price: item.price,
        quantity: quantity,
        imageUrl: item.imageUrl,
      );
      emit(state.copyWith(cart: cart));
    }
  }

  void clearCart() {
    emit(state.copyWith(cart: []));
  }

  Future<OrderModel> createOrder(
    String customerId,
    String customerEmail,
  ) async {
    if (state.cart.isEmpty) {
      throw Exception('Cart is empty');
    }

    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      customerId: customerId,
      customerEmail: customerEmail,
      items: state.cart,
      total: state.cartTotal,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    try {
      await _firestore.collection('orders').doc(order.id).set(order.toJson());
      debugPrint('✅ Order created: ${order.id}');
      return order;
    } catch (e) {
      debugPrint('❌ Error creating order: $e');
      rethrow;
    }
  }

  Future<void> completeOrder(
    String orderId,
    String paymentMethod,
    String paymentId,
  ) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'paid',
        'paymentMethod': paymentMethod,
        'paymentId': paymentId,
      });

      clearCart();
      await loadOrders();
      debugPrint('✅ Order completed: $orderId');
    } catch (e) {
      debugPrint('❌ Error completing order: $e');
      rethrow;
    }
  }

  Future<void> loadOrders() async {
    // Load user's orders (implement based on your needs)
    // For now, just placeholder
    emit(state.copyWith(orders: []));
  }
}

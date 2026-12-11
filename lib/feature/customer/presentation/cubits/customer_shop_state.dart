import '../../../pos/data/models/product_model.dart';
import '../../data/models/order_model.dart';

class CustomerShopState {
  final List<ProductModel> products;
  final List<ProductModel> filteredProducts;
  final List<OrderItem> cart;
  final bool isLoading;
  final String searchQuery;
  final List<OrderModel> orders;

  CustomerShopState({
    required this.products,
    required this.filteredProducts,
    required this.cart,
    this.isLoading = false,
    this.searchQuery = '',
    required this.orders,
  });

  factory CustomerShopState.initial() {
    return CustomerShopState(
      products: [],
      filteredProducts: [],
      cart: [],
      isLoading: true,
      orders: [],
    );
  }

  CustomerShopState copyWith({
    List<ProductModel>? products,
    List<ProductModel>? filteredProducts,
    List<OrderItem>? cart,
    bool? isLoading,
    String? searchQuery,
    List<OrderModel>? orders,
  }) {
    return CustomerShopState(
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      cart: cart ?? this.cart,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      orders: orders ?? this.orders,
    );
  }

  double get cartTotal {
    return cart.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  int get cartItemCount {
    return cart.fold(0, (sum, item) => sum + item.quantity);
  }
}

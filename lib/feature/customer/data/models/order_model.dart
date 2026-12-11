import '../../../pos/data/models/product_model.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String customerEmail;
  final List<OrderItem> items;
  final double total;
  final String status; // 'pending', 'paid', 'completed', 'cancelled'
  final DateTime createdAt;
  final String? paymentMethod;
  final String? paymentId;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.customerEmail,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
    this.paymentMethod,
    this.paymentId,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      customerId: json['customerId'] ?? '',
      customerEmail: json['customerEmail'] ?? '',
      items:
          (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      total: (json['total'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      paymentMethod: json['paymentMethod'],
      paymentId: json['paymentId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerEmail': customerEmail,
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
    };
  }
}

class OrderItem {
  final String barcode;
  final String name;
  final double price;
  final int quantity;
  final String? imageUrl;

  OrderItem({
    required this.barcode,
    required this.name,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      barcode: json['barcode'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'barcode': barcode,
      'name': name,
      'price': price,
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }

  factory OrderItem.fromProduct(ProductModel product, int quantity) {
    return OrderItem(
      barcode: product.barcode,
      name: product.name,
      price: product.price,
      quantity: quantity,
      imageUrl: product.imageUrl,
    );
  }
}

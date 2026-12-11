import 'package:equatable/equatable.dart';

/// Batch/Lot tracking model for inventory with expiry dates
class BatchModel extends Equatable {
  final String id;
  final String productBarcode;
  final String batchNumber;
  final DateTime? manufactureDate;
  final DateTime expiryDate;
  final int quantity;
  final double costPrice;
  final String? supplierId;
  final DateTime receivedDate;
  final String? purchaseOrderId;
  final bool isActive;
  final String? notes;

  const BatchModel({
    required this.id,
    required this.productBarcode,
    required this.batchNumber,
    this.manufactureDate,
    required this.expiryDate,
    required this.quantity,
    required this.costPrice,
    this.supplierId,
    required this.receivedDate,
    this.purchaseOrderId,
    this.isActive = true,
    this.notes,
  });

  /// Check if batch is expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Check if batch is near expiry (within 30 days)
  bool get isNearExpiry {
    final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
    return daysUntilExpiry <= 30 && daysUntilExpiry > 0;
  }

  /// Days until expiry
  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['id'] as String,
      productBarcode: json['productBarcode'] as String,
      batchNumber: json['batchNumber'] as String,
      manufactureDate: json['manufactureDate'] != null
          ? (json['manufactureDate'] is String
                ? DateTime.parse(json['manufactureDate'])
                : json['manufactureDate'] as DateTime)
          : null,
      expiryDate: json['expiryDate'] is String
          ? DateTime.parse(json['expiryDate'])
          : json['expiryDate'] as DateTime,
      quantity: json['quantity'] as int,
      costPrice: (json['costPrice'] as num).toDouble(),
      supplierId: json['supplierId'] as String?,
      receivedDate: json['receivedDate'] is String
          ? DateTime.parse(json['receivedDate'])
          : json['receivedDate'] as DateTime,
      purchaseOrderId: json['purchaseOrderId'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productBarcode': productBarcode,
      'batchNumber': batchNumber,
      'manufactureDate': manufactureDate?.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'quantity': quantity,
      'costPrice': costPrice,
      'supplierId': supplierId,
      'receivedDate': receivedDate.toIso8601String(),
      'purchaseOrderId': purchaseOrderId,
      'isActive': isActive,
      'notes': notes,
    };
  }

  BatchModel copyWith({
    String? id,
    String? productBarcode,
    String? batchNumber,
    DateTime? manufactureDate,
    DateTime? expiryDate,
    int? quantity,
    double? costPrice,
    String? supplierId,
    DateTime? receivedDate,
    String? purchaseOrderId,
    bool? isActive,
    String? notes,
  }) {
    return BatchModel(
      id: id ?? this.id,
      productBarcode: productBarcode ?? this.productBarcode,
      batchNumber: batchNumber ?? this.batchNumber,
      manufactureDate: manufactureDate ?? this.manufactureDate,
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      costPrice: costPrice ?? this.costPrice,
      supplierId: supplierId ?? this.supplierId,
      receivedDate: receivedDate ?? this.receivedDate,
      purchaseOrderId: purchaseOrderId ?? this.purchaseOrderId,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productBarcode,
    batchNumber,
    manufactureDate,
    expiryDate,
    quantity,
    costPrice,
    supplierId,
    receivedDate,
    purchaseOrderId,
    isActive,
    notes,
  ];
}

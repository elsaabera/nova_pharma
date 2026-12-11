/// Enhanced Product Model with enterprise features
/// Backward compatible with existing data
class ProductModel {
  // Core fields (existing)
  final String barcode;
  final String name;
  final double price;
  final int quantity;
  final String company;
  final int stock;
  final String? imageUrl;

  // Enterprise fields (new)
  final String? categoryId;
  final String? supplierId;
  final String? description;
  final String? genericName;
  final String? dosageForm; // tablet, capsule, syrup, injection
  final String? strength; // e.g., "500mg", "10ml"
  final String? unitOfMeasure; // box, strip, bottle, piece
  final int? reorderLevel; // Alert when stock falls below this
  final double? costPrice; // Purchase price
  final String? sku; // Stock Keeping Unit
  final bool requiresPrescription;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? branchId; // For multi-branch support
  final Map<String, dynamic>? metadata; // For additional custom fields

  ProductModel({
    required this.barcode,
    required this.name,
    required this.price,
    required this.quantity,
    required this.company,
    required this.stock,
    this.imageUrl,
    // Enterprise fields with defaults
    this.categoryId,
    this.supplierId,
    this.description,
    this.genericName,
    this.dosageForm,
    this.strength,
    this.unitOfMeasure,
    this.reorderLevel,
    this.costPrice,
    this.sku,
    this.requiresPrescription = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.branchId,
    this.metadata,
  });

  /// Check if product needs reordering
  bool get needsReorder => reorderLevel != null && stock <= reorderLevel!;

  /// Profit margin percentage
  double? get profitMargin {
    if (costPrice == null || costPrice == 0) return null;
    return ((price - costPrice!) / costPrice!) * 100;
  }

  Map<String, dynamic> toJson() => {
    // Existing fields
    'barcode': barcode,
    'name': name,
    'price': price,
    'quantity': quantity,
    'company': company,
    'stock': stock,
    'imageUrl': imageUrl,
    // Enterprise fields
    'categoryId': categoryId,
    'supplierId': supplierId,
    'description': description,
    'genericName': genericName,
    'dosageForm': dosageForm,
    'strength': strength,
    'unitOfMeasure': unitOfMeasure,
    'reorderLevel': reorderLevel,
    'costPrice': costPrice,
    'sku': sku,
    'requiresPrescription': requiresPrescription,
    'isActive': isActive,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'branchId': branchId,
    'metadata': metadata,
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      // Existing fields (backward compatible)
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      barcode: json['barcode'] ?? '',
      company: json['company'] ?? '',
      stock: json['stock'] ?? 0,
      quantity: json['quantity'] ?? 0,
      imageUrl: json['imageUrl'] ?? 'assets/images/medicine.jpg',
      // Enterprise fields (safe with null defaults)
      categoryId: json['categoryId'] as String?,
      supplierId: json['supplierId'] as String?,
      description: json['description'] as String?,
      genericName: json['genericName'] as String?,
      dosageForm: json['dosageForm'] as String?,
      strength: json['strength'] as String?,
      unitOfMeasure: json['unitOfMeasure'] as String?,
      reorderLevel: json['reorderLevel'] as int?,
      costPrice: json['costPrice'] != null
          ? (json['costPrice'] as num).toDouble()
          : null,
      sku: json['sku'] as String?,
      requiresPrescription: json['requiresPrescription'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] is String
                ? DateTime.parse(json['createdAt'])
                : json['createdAt'] as DateTime)
          : null,
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] is String
                ? DateTime.parse(json['updatedAt'])
                : json['updatedAt'] as DateTime)
          : null,
      branchId: json['branchId'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  ProductModel copyWith({
    String? barcode,
    String? name,
    double? price,
    int? quantity,
    String? company,
    int? stock,
    String? imageUrl,
    String? categoryId,
    String? supplierId,
    String? description,
    String? genericName,
    String? dosageForm,
    String? strength,
    String? unitOfMeasure,
    int? reorderLevel,
    double? costPrice,
    String? sku,
    bool? requiresPrescription,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? branchId,
    Map<String, dynamic>? metadata,
  }) {
    return ProductModel(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      company: company ?? this.company,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      supplierId: supplierId ?? this.supplierId,
      description: description ?? this.description,
      genericName: genericName ?? this.genericName,
      dosageForm: dosageForm ?? this.dosageForm,
      strength: strength ?? this.strength,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      costPrice: costPrice ?? this.costPrice,
      sku: sku ?? this.sku,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      branchId: branchId ?? this.branchId,
      metadata: metadata ?? this.metadata,
    );
  }
}

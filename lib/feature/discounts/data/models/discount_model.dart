import 'package:cloud_firestore/cloud_firestore.dart';

/// Discount type enumeration
enum DiscountType {
  percentage,
  fixedAmount,
  bogo, // Buy One Get One
  buyXGetY, // Buy X Get Y Free
  bundle, // Bundle pricing
}

/// Extension for DiscountType labels
extension DiscountTypeExtension on DiscountType {
  String get label {
    switch (this) {
      case DiscountType.percentage:
        return 'Percentage Off';
      case DiscountType.fixedAmount:
        return 'Fixed Amount Off';
      case DiscountType.bogo:
        return 'Buy One Get One';
      case DiscountType.buyXGetY:
        return 'Buy X Get Y';
      case DiscountType.bundle:
        return 'Bundle Discount';
    }
  }

  String get description {
    switch (this) {
      case DiscountType.percentage:
        return 'Percentage discount on purchase';
      case DiscountType.fixedAmount:
        return 'Fixed amount off total';
      case DiscountType.bogo:
        return 'Buy one product, get one free';
      case DiscountType.buyXGetY:
        return 'Buy X items, get Y items free';
      case DiscountType.bundle:
        return 'Special bundle pricing';
    }
  }
}

/// Discount scope enumeration
enum DiscountScope {
  product, // Specific products
  category, // Product categories
  cart, // Entire cart
  customer, // Specific customers
}

/// Extension for DiscountScope labels
extension DiscountScopeExtension on DiscountScope {
  String get label {
    switch (this) {
      case DiscountScope.product:
        return 'Product-Specific';
      case DiscountScope.category:
        return 'Category-Specific';
      case DiscountScope.cart:
        return 'Cart-Level';
      case DiscountScope.customer:
        return 'Customer-Specific';
    }
  }
}

/// Discount model representing a promotional discount or offer
class DiscountModel {
  final String id;
  final String name;
  final String description;
  final String? code; // Coupon code (optional)
  final DiscountType type;
  final DiscountScope scope;
  final double value; // Percentage (0-100) or fixed amount

  // Applicable items
  final List<String> applicableProducts; // Product barcodes
  final List<String> applicableCategories; // Category IDs
  final List<String> applicableCustomers; // Customer IDs

  // Rules
  final double? minPurchaseAmount;
  final int? minQuantity;
  final double? maxDiscountAmount; // Cap on discount
  final int? maxUsesPerCustomer;
  final int? maxTotalUses;
  final int currentUses;

  // Schedule
  final DateTime validFrom;
  final DateTime validTo;
  final List<int>? daysOfWeek; // 0-6 (Sunday-Saturday)
  final Map<String, int>? hoursOfDay; // {start: 9, end: 17}

  // Settings
  final bool isActive;
  final bool autoApply; // Auto-apply if eligible
  final bool isStackable; // Can combine with other discounts
  final int priority; // Higher priority applies first

  // BOGO/BuyXGetY specific
  final int? buyQuantity;
  final int? getQuantity;

  // Bundle specific
  final int? bundleSize;
  final double? bundlePrice;

  // Metadata
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastUsedAt;

  DiscountModel({
    required this.id,
    required this.name,
    required this.description,
    this.code,
    required this.type,
    required this.scope,
    required this.value,
    this.applicableProducts = const [],
    this.applicableCategories = const [],
    this.applicableCustomers = const [],
    this.minPurchaseAmount,
    this.minQuantity,
    this.maxDiscountAmount,
    this.maxUsesPerCustomer,
    this.maxTotalUses,
    this.currentUses = 0,
    required this.validFrom,
    required this.validTo,
    this.daysOfWeek,
    this.hoursOfDay,
    this.isActive = true,
    this.autoApply = false,
    this.isStackable = false,
    this.priority = 0,
    this.buyQuantity,
    this.getQuantity,
    this.bundleSize,
    this.bundlePrice,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.lastUsedAt,
  });

  /// Calculate discount amount for given subtotal and quantity
  double calculateDiscount({
    required double subtotal,
    required int quantity,
    double? productPrice,
  }) {
    double discount = 0.0;

    switch (type) {
      case DiscountType.percentage:
        discount = (subtotal * value) / 100;
        break;

      case DiscountType.fixedAmount:
        discount = value;
        break;

      case DiscountType.bogo:
      case DiscountType.buyXGetY:
        if (buyQuantity != null &&
            getQuantity != null &&
            productPrice != null) {
          final totalRequired = buyQuantity! + getQuantity!;
          final completeGroups = quantity ~/ totalRequired;
          final freeItems = completeGroups * getQuantity!;
          discount = freeItems * productPrice;
        }
        break;

      case DiscountType.bundle:
        if (bundleSize != null && bundlePrice != null && productPrice != null) {
          final bundleCount = quantity ~/ bundleSize!;
          final normalPrice = bundleCount * bundleSize! * productPrice;
          final discountedPrice = bundleCount * bundlePrice!;
          discount = normalPrice - discountedPrice;
        }
        break;
    }

    // Apply maximum discount cap if set
    if (maxDiscountAmount != null && discount > maxDiscountAmount!) {
      discount = maxDiscountAmount!;
    }

    return discount;
  }

  /// Check if discount is currently valid
  bool get isValid {
    final now = DateTime.now();

    // Check active status
    if (!isActive) return false;

    // Check date range
    if (now.isBefore(validFrom) || now.isAfter(validTo)) return false;

    // Check day of week
    if (daysOfWeek != null && !daysOfWeek!.contains(now.weekday % 7)) {
      return false;
    }

    // Check hours of day
    if (hoursOfDay != null) {
      final start = hoursOfDay!['start'] ?? 0;
      final end = hoursOfDay!['end'] ?? 24;
      if (now.hour < start || now.hour >= end) return false;
    }

    // Check usage limits
    if (maxTotalUses != null && currentUses >= maxTotalUses!) {
      return false;
    }

    return true;
  }

  /// Check if discount is applicable to a specific product
  bool isApplicableToProduct(String barcode) {
    if (scope == DiscountScope.cart) return true;
    if (scope == DiscountScope.product) {
      return applicableProducts.contains(barcode);
    }
    return false;
  }

  /// Check if discount is applicable to a category
  bool isApplicableToCategory(String categoryId) {
    if (scope == DiscountScope.cart) return true;
    if (scope == DiscountScope.category) {
      return applicableCategories.contains(categoryId);
    }
    return false;
  }

  /// Check if discount is applicable to a customer
  bool isApplicableToCustomer(String customerId) {
    if (scope != DiscountScope.customer) return true;
    return applicableCustomers.contains(customerId);
  }

  /// Check if minimum requirements are met
  bool meetsRequirements({required double subtotal, required int quantity}) {
    if (minPurchaseAmount != null && subtotal < minPurchaseAmount!) {
      return false;
    }

    if (minQuantity != null && quantity < minQuantity!) {
      return false;
    }

    return true;
  }

  /// Check if customer can use this discount
  bool canCustomerUse(String customerId, int customerUsageCount) {
    if (maxUsesPerCustomer != null &&
        customerUsageCount >= maxUsesPerCustomer!) {
      return false;
    }
    return true;
  }

  /// Get display text for discount value
  String get valueDisplay {
    switch (type) {
      case DiscountType.percentage:
        return '${value.toStringAsFixed(0)}% OFF';
      case DiscountType.fixedAmount:
        return 'ETB ${value.toStringAsFixed(2)} OFF';
      case DiscountType.bogo:
        return 'Buy $buyQuantity Get $getQuantity Free';
      case DiscountType.buyXGetY:
        return 'Buy $buyQuantity Get $getQuantity Free';
      case DiscountType.bundle:
        return '$bundleSize for ETB ${bundlePrice?.toStringAsFixed(2)}';
    }
  }

  /// Get status text
  String get statusText {
    if (!isActive) return 'Inactive';
    if (!isValid) return 'Expired';
    if (maxTotalUses != null && currentUses >= maxTotalUses!) {
      return 'Used Up';
    }
    return 'Active';
  }

  /// Copy with method
  DiscountModel copyWith({
    String? id,
    String? name,
    String? description,
    String? code,
    DiscountType? type,
    DiscountScope? scope,
    double? value,
    List<String>? applicableProducts,
    List<String>? applicableCategories,
    List<String>? applicableCustomers,
    double? minPurchaseAmount,
    int? minQuantity,
    double? maxDiscountAmount,
    int? maxUsesPerCustomer,
    int? maxTotalUses,
    int? currentUses,
    DateTime? validFrom,
    DateTime? validTo,
    List<int>? daysOfWeek,
    Map<String, int>? hoursOfDay,
    bool? isActive,
    bool? autoApply,
    bool? isStackable,
    int? priority,
    int? buyQuantity,
    int? getQuantity,
    int? bundleSize,
    double? bundlePrice,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastUsedAt,
  }) {
    return DiscountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      code: code ?? this.code,
      type: type ?? this.type,
      scope: scope ?? this.scope,
      value: value ?? this.value,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      applicableCategories: applicableCategories ?? this.applicableCategories,
      applicableCustomers: applicableCustomers ?? this.applicableCustomers,
      minPurchaseAmount: minPurchaseAmount ?? this.minPurchaseAmount,
      minQuantity: minQuantity ?? this.minQuantity,
      maxDiscountAmount: maxDiscountAmount ?? this.maxDiscountAmount,
      maxUsesPerCustomer: maxUsesPerCustomer ?? this.maxUsesPerCustomer,
      maxTotalUses: maxTotalUses ?? this.maxTotalUses,
      currentUses: currentUses ?? this.currentUses,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      hoursOfDay: hoursOfDay ?? this.hoursOfDay,
      isActive: isActive ?? this.isActive,
      autoApply: autoApply ?? this.autoApply,
      isStackable: isStackable ?? this.isStackable,
      priority: priority ?? this.priority,
      buyQuantity: buyQuantity ?? this.buyQuantity,
      getQuantity: getQuantity ?? this.getQuantity,
      bundleSize: bundleSize ?? this.bundleSize,
      bundlePrice: bundlePrice ?? this.bundlePrice,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'code': code,
      'type': type.name,
      'scope': scope.name,
      'value': value,
      'applicableProducts': applicableProducts,
      'applicableCategories': applicableCategories,
      'applicableCustomers': applicableCustomers,
      'minPurchaseAmount': minPurchaseAmount,
      'minQuantity': minQuantity,
      'maxDiscountAmount': maxDiscountAmount,
      'maxUsesPerCustomer': maxUsesPerCustomer,
      'maxTotalUses': maxTotalUses,
      'currentUses': currentUses,
      'validFrom': Timestamp.fromDate(validFrom),
      'validTo': Timestamp.fromDate(validTo),
      'daysOfWeek': daysOfWeek,
      'hoursOfDay': hoursOfDay,
      'isActive': isActive,
      'autoApply': autoApply,
      'isStackable': isStackable,
      'priority': priority,
      'buyQuantity': buyQuantity,
      'getQuantity': getQuantity,
      'bundleSize': bundleSize,
      'bundlePrice': bundlePrice,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastUsedAt': lastUsedAt != null ? Timestamp.fromDate(lastUsedAt!) : null,
    };
  }

  /// Create from JSON
  factory DiscountModel.fromJson(Map<String, dynamic> json) {
    return DiscountModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      code: json['code'] as String?,
      type: DiscountType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DiscountType.percentage,
      ),
      scope: DiscountScope.values.firstWhere(
        (e) => e.name == json['scope'],
        orElse: () => DiscountScope.cart,
      ),
      value: (json['value'] as num).toDouble(),
      applicableProducts: List<String>.from(json['applicableProducts'] ?? []),
      applicableCategories: List<String>.from(
        json['applicableCategories'] ?? [],
      ),
      applicableCustomers: List<String>.from(json['applicableCustomers'] ?? []),
      minPurchaseAmount: json['minPurchaseAmount'] != null
          ? (json['minPurchaseAmount'] as num).toDouble()
          : null,
      minQuantity: json['minQuantity'] as int?,
      maxDiscountAmount: json['maxDiscountAmount'] != null
          ? (json['maxDiscountAmount'] as num).toDouble()
          : null,
      maxUsesPerCustomer: json['maxUsesPerCustomer'] as int?,
      maxTotalUses: json['maxTotalUses'] as int?,
      currentUses: json['currentUses'] as int? ?? 0,
      validFrom: (json['validFrom'] as Timestamp).toDate(),
      validTo: (json['validTo'] as Timestamp).toDate(),
      daysOfWeek: json['daysOfWeek'] != null
          ? List<int>.from(json['daysOfWeek'])
          : null,
      hoursOfDay: json['hoursOfDay'] != null
          ? Map<String, int>.from(json['hoursOfDay'])
          : null,
      isActive: json['isActive'] as bool? ?? true,
      autoApply: json['autoApply'] as bool? ?? false,
      isStackable: json['isStackable'] as bool? ?? false,
      priority: json['priority'] as int? ?? 0,
      buyQuantity: json['buyQuantity'] as int?,
      getQuantity: json['getQuantity'] as int?,
      bundleSize: json['bundleSize'] as int?,
      bundlePrice: json['bundlePrice'] != null
          ? (json['bundlePrice'] as num).toDouble()
          : null,
      createdBy: json['createdBy'] as String,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
      lastUsedAt: json['lastUsedAt'] != null
          ? (json['lastUsedAt'] as Timestamp).toDate()
          : null,
    );
  }

  @override
  String toString() {
    return 'DiscountModel(id: $id, name: $name, type: ${type.name}, value: $value, isActive: $isActive)';
  }
}

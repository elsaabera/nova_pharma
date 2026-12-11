import 'product_model.dart';

/// Enhanced Invoice Model with enterprise features
/// Backward compatible with existing invoice data
class InvoiceModel {
  // Core fields (existing)
  final String id;
  final DateTime date;
  final List<ProductModel> products;
  final double total;
  final bool isSynced;

  // Enterprise fields (new)
  final String? customerId; // Link to customer
  final String? customerName;
  final String? employeeId; // Who processed the sale
  final String? employeeName;
  final String? branchId;
  final String? paymentMethod; // cash, card, mobile, credit
  final String? paymentReference;
  final double? discount;
  final String? discountType; // percentage, fixed
  final double? tax;
  final double? taxRate;
  final double? subtotal;
  final String? notes;
  final String status; // completed, returned, cancelled
  final String? returnedFromInvoiceId; // If this is a return invoice
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  /// Set during sync when stock conflicts were detected:
  /// 'adjusted' = quantities reduced to available stock,
  /// 'skipped_all_items_out_of_stock' = sale could not be synced at all.
  final String? stockConflict;

  InvoiceModel({
    required this.id,
    required this.date,
    required this.products,
    required this.total,
    this.isSynced = false,
    // Enterprise fields with defaults
    this.customerId,
    this.customerName,
    this.employeeId,
    this.employeeName,
    this.branchId,
    this.paymentMethod,
    this.paymentReference,
    this.discount,
    this.discountType,
    this.tax,
    this.taxRate,
    this.subtotal,
    this.notes,
    this.status = 'completed',
    this.returnedFromInvoiceId,
    this.updatedAt,
    this.metadata,
    this.stockConflict,
  });

  /// Check if invoice is a return
  bool get isReturn => returnedFromInvoiceId != null;

  /// Check if invoice is cancelled
  bool get isCancelled => status == 'cancelled';

  /// True when sync detected a stock conflict on this invoice
  bool get hasStockConflict => stockConflict != null;

  /// Calculate total items
  int get totalItems => products.fold(0, (sum, p) => sum + p.quantity);

  Map<String, dynamic> toJson() => {
    // Existing fields
    'id': id,
    'date': date.toIso8601String(),
    'products': products.map((p) => p.toJson()).toList(),
    'total': total,
    'isSynced': isSynced,
    // Enterprise fields
    'customerId': customerId,
    'customerName': customerName,
    'employeeId': employeeId,
    'employeeName': employeeName,
    'branchId': branchId,
    'paymentMethod': paymentMethod,
    'paymentReference': paymentReference,
    'discount': discount,
    'discountType': discountType,
    'tax': tax,
    'taxRate': taxRate,
    'subtotal': subtotal,
    'notes': notes,
    'status': status,
    'returnedFromInvoiceId': returnedFromInvoiceId,
    'updatedAt': updatedAt?.toIso8601String(),
    'metadata': metadata,
    'stockConflict': stockConflict,
  };

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      // Existing fields (backward compatible)
      id: json['id'] ?? 'UNKNOWN',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      products:
          (json['products'] as List?)
              ?.map((p) => ProductModel.fromJson(Map<String, dynamic>.from(p)))
              .toList() ??
          [],
      isSynced: json['isSynced'] ?? false,
      // Enterprise fields (safe with null defaults)
      customerId: json['customerId'] as String?,
      customerName: json['customerName'] as String?,
      employeeId: json['employeeId'] as String?,
      employeeName: json['employeeName'] as String?,
      branchId: json['branchId'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      paymentReference: json['paymentReference'] as String?,
      discount: json['discount'] != null
          ? (json['discount'] as num).toDouble()
          : null,
      discountType: json['discountType'] as String?,
      tax: json['tax'] != null ? (json['tax'] as num).toDouble() : null,
      taxRate: json['taxRate'] != null
          ? (json['taxRate'] as num).toDouble()
          : null,
      subtotal: json['subtotal'] != null
          ? (json['subtotal'] as num).toDouble()
          : null,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'completed',
      returnedFromInvoiceId: json['returnedFromInvoiceId'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
      stockConflict: json['stockConflict']?.toString(),
    );
  }

  InvoiceModel copyWith({
    String? id,
    DateTime? date,
    List<ProductModel>? products,
    double? total,
    bool? isSynced,
    String? customerId,
    String? customerName,
    String? employeeId,
    String? employeeName,
    String? branchId,
    String? paymentMethod,
    String? paymentReference,
    double? discount,
    String? discountType,
    double? tax,
    double? taxRate,
    double? subtotal,
    String? notes,
    String? status,
    String? returnedFromInvoiceId,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
    String? stockConflict,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      date: date ?? this.date,
      products: products ?? this.products,
      total: total ?? this.total,
      isSynced: isSynced ?? this.isSynced,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      branchId: branchId ?? this.branchId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentReference: paymentReference ?? this.paymentReference,
      discount: discount ?? this.discount,
      discountType: discountType ?? this.discountType,
      tax: tax ?? this.tax,
      taxRate: taxRate ?? this.taxRate,
      subtotal: subtotal ?? this.subtotal,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      returnedFromInvoiceId:
          returnedFromInvoiceId ?? this.returnedFromInvoiceId,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
      stockConflict: stockConflict ?? this.stockConflict,
    );
  }
}

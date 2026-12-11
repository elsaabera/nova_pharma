import 'package:equatable/equatable.dart';

/// Status of a return request
enum ReturnStatus { pending, approved, rejected, completed }

/// Method used for refund
enum RefundMethod { cash, card, mobileTransfer, storeCredit }

/// Return/Refund model for handling product returns
class ReturnModel extends Equatable {
  final String id;
  final String invoiceId;
  final String customerId;
  final String? customerName;
  final String? customerEmail;
  final List<ReturnItemModel> items;
  final double totalAmount;
  final String reason;
  final ReturnStatus status;
  final String requestedBy;
  final String? processedBy;
  final DateTime returnDate;
  final DateTime? processedDate;
  final RefundMethod refundMethod;
  final String? refundReference;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReturnModel({
    required this.id,
    required this.invoiceId,
    required this.customerId,
    this.customerName,
    this.customerEmail,
    required this.items,
    required this.totalAmount,
    required this.reason,
    this.status = ReturnStatus.pending,
    required this.requestedBy,
    this.processedBy,
    required this.returnDate,
    this.processedDate,
    this.refundMethod = RefundMethod.cash,
    this.refundReference,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReturnModel.fromJson(Map<String, dynamic> json) {
    return ReturnModel(
      id: json['id'] as String,
      invoiceId: json['invoiceId'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String?,
      customerEmail: json['customerEmail'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((item) => ReturnItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      reason: json['reason'] as String,
      status: ReturnStatus.values.firstWhere(
        (e) =>
            e.name == json['status'] ||
            e.toString() == 'ReturnStatus.${json['status']}',
        orElse: () => ReturnStatus.pending,
      ),
      requestedBy: json['requestedBy'] as String,
      processedBy: json['processedBy'] as String?,
      returnDate: json['returnDate'] is String
          ? DateTime.parse(json['returnDate'])
          : (json['returnDate'] as DateTime),
      processedDate: json['processedDate'] != null
          ? (json['processedDate'] is String
                ? DateTime.parse(json['processedDate'])
                : (json['processedDate'] as DateTime))
          : null,
      refundMethod: RefundMethod.values.firstWhere(
        (e) =>
            e.name == json['refundMethod'] ||
            e.toString() == 'RefundMethod.${json['refundMethod']}',
        orElse: () => RefundMethod.cash,
      ),
      refundReference: json['refundReference'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] is String
          ? DateTime.parse(json['createdAt'])
          : (json['createdAt'] as DateTime),
      updatedAt: json['updatedAt'] is String
          ? DateTime.parse(json['updatedAt'])
          : (json['updatedAt'] as DateTime),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'reason': reason,
      'status': status.name,
      'requestedBy': requestedBy,
      'processedBy': processedBy,
      'returnDate': returnDate.toIso8601String(),
      'processedDate': processedDate?.toIso8601String(),
      'refundMethod': refundMethod.name,
      'refundReference': refundReference,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  ReturnModel copyWith({
    String? id,
    String? invoiceId,
    String? customerId,
    String? customerName,
    String? customerEmail,
    List<ReturnItemModel>? items,
    double? totalAmount,
    String? reason,
    ReturnStatus? status,
    String? requestedBy,
    String? processedBy,
    DateTime? returnDate,
    DateTime? processedDate,
    RefundMethod? refundMethod,
    String? refundReference,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReturnModel(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      processedBy: processedBy ?? this.processedBy,
      returnDate: returnDate ?? this.returnDate,
      processedDate: processedDate ?? this.processedDate,
      refundMethod: refundMethod ?? this.refundMethod,
      refundReference: refundReference ?? this.refundReference,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    customerId,
    customerName,
    customerEmail,
    items,
    totalAmount,
    reason,
    status,
    requestedBy,
    processedBy,
    returnDate,
    processedDate,
    refundMethod,
    refundReference,
    notes,
    createdAt,
    updatedAt,
  ];
}

/// Reason for returning an item
enum ReturnReason {
  damaged,
  expired,
  wrongItem,
  customerRequest,
  qualityIssue,
  other,
}

/// Individual item in a return
class ReturnItemModel extends Equatable {
  final String productBarcode;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? batchNumber;
  final ReturnReason returnReason;
  final String? returnReasonDetail;
  final bool isRestockable;

  const ReturnItemModel({
    required this.productBarcode,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.batchNumber,
    required this.returnReason,
    this.returnReasonDetail,
    this.isRestockable = true,
  });

  factory ReturnItemModel.fromJson(Map<String, dynamic> json) {
    return ReturnItemModel(
      productBarcode: json['productBarcode'] as String,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      batchNumber: json['batchNumber'] as String?,
      returnReason: ReturnReason.values.firstWhere(
        (e) =>
            e.name == json['returnReason'] ||
            e.toString() == 'ReturnReason.${json['returnReason']}',
        orElse: () => ReturnReason.other,
      ),
      returnReasonDetail: json['returnReasonDetail'] as String?,
      isRestockable: json['isRestockable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productBarcode': productBarcode,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'batchNumber': batchNumber,
      'returnReason': returnReason.name,
      'returnReasonDetail': returnReasonDetail,
      'isRestockable': isRestockable,
    };
  }

  ReturnItemModel copyWith({
    String? productBarcode,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    String? batchNumber,
    ReturnReason? returnReason,
    String? returnReasonDetail,
    bool? isRestockable,
  }) {
    return ReturnItemModel(
      productBarcode: productBarcode ?? this.productBarcode,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      batchNumber: batchNumber ?? this.batchNumber,
      returnReason: returnReason ?? this.returnReason,
      returnReasonDetail: returnReasonDetail ?? this.returnReasonDetail,
      isRestockable: isRestockable ?? this.isRestockable,
    );
  }

  @override
  List<Object?> get props => [
    productBarcode,
    productName,
    quantity,
    unitPrice,
    totalPrice,
    batchNumber,
    returnReason,
    returnReasonDetail,
    isRestockable,
  ];
}

/// Extension for user-friendly labels
extension ReturnStatusExtension on ReturnStatus {
  String get label {
    switch (this) {
      case ReturnStatus.pending:
        return 'Pending Review';
      case ReturnStatus.approved:
        return 'Approved';
      case ReturnStatus.rejected:
        return 'Rejected';
      case ReturnStatus.completed:
        return 'Completed';
    }
  }
}

extension RefundMethodExtension on RefundMethod {
  String get label {
    switch (this) {
      case RefundMethod.cash:
        return 'Cash';
      case RefundMethod.card:
        return 'Card';
      case RefundMethod.mobileTransfer:
        return 'Mobile Transfer';
      case RefundMethod.storeCredit:
        return 'Store Credit';
    }
  }
}

extension ReturnReasonExtension on ReturnReason {
  String get label {
    switch (this) {
      case ReturnReason.damaged:
        return 'Damaged Product';
      case ReturnReason.expired:
        return 'Expired Product';
      case ReturnReason.wrongItem:
        return 'Wrong Item';
      case ReturnReason.customerRequest:
        return 'Customer Request';
      case ReturnReason.qualityIssue:
        return 'Quality Issue';
      case ReturnReason.other:
        return 'Other';
    }
  }
}

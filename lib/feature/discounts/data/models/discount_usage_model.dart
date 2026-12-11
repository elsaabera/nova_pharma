import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a single use of a discount
class DiscountUsageModel {
  final String id;
  final String discountId;
  final String discountName;
  final String invoiceId;
  final String customerId;
  final String? customerName;
  final double originalAmount;
  final double discountAmount;
  final double finalAmount;
  final DateTime appliedAt;
  final String appliedBy; // User who applied it (cashier)

  DiscountUsageModel({
    required this.id,
    required this.discountId,
    required this.discountName,
    required this.invoiceId,
    required this.customerId,
    this.customerName,
    required this.originalAmount,
    required this.discountAmount,
    required this.finalAmount,
    required this.appliedAt,
    required this.appliedBy,
  });

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'discountId': discountId,
      'discountName': discountName,
      'invoiceId': invoiceId,
      'customerId': customerId,
      'customerName': customerName,
      'originalAmount': originalAmount,
      'discountAmount': discountAmount,
      'finalAmount': finalAmount,
      'appliedAt': Timestamp.fromDate(appliedAt),
      'appliedBy': appliedBy,
    };
  }

  /// Create from JSON
  factory DiscountUsageModel.fromJson(Map<String, dynamic> json) {
    return DiscountUsageModel(
      id: json['id'] as String,
      discountId: json['discountId'] as String,
      discountName: json['discountName'] as String,
      invoiceId: json['invoiceId'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String?,
      originalAmount: (json['originalAmount'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      finalAmount: (json['finalAmount'] as num).toDouble(),
      appliedAt: (json['appliedAt'] as Timestamp).toDate(),
      appliedBy: json['appliedBy'] as String,
    );
  }

  @override
  String toString() {
    return 'DiscountUsageModel(id: $id, discount: $discountName, amount: $discountAmount)';
  }
}

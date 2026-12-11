/// Status of a commission payment
enum CommissionStatus { pending, approved, paid, rejected }

/// Commission record for an employee's sales performance
class CommissionModel {
  final String id;
  final String employeeId;
  final String employeeEmail;
  final String? employeeName;
  final int periodMonth; // 1-12
  final int periodYear;
  final double totalSales; // Total invoice value for the period
  final double commissionRate; // Percentage, e.g. 5.0 = 5%
  final double commissionAmount; // totalSales * commissionRate / 100
  final int invoiceCount; // Number of invoices in this period
  final CommissionStatus status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? paidBy;
  final DateTime? paidAt;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommissionModel({
    required this.id,
    required this.employeeId,
    required this.employeeEmail,
    this.employeeName,
    required this.periodMonth,
    required this.periodYear,
    required this.totalSales,
    required this.commissionRate,
    required this.commissionAmount,
    required this.invoiceCount,
    this.status = CommissionStatus.pending,
    this.approvedBy,
    this.approvedAt,
    this.paidBy,
    this.paidAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String get periodLabel {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[periodMonth - 1]} $periodYear';
  }

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      id: json['id'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeEmail: json['employeeEmail'] as String? ?? '',
      employeeName: json['employeeName'] as String?,
      periodMonth: (json['periodMonth'] as num?)?.toInt() ?? 1,
      periodYear: (json['periodYear'] as num?)?.toInt() ?? DateTime.now().year,
      totalSales: (json['totalSales'] as num?)?.toDouble() ?? 0.0,
      commissionRate: (json['commissionRate'] as num?)?.toDouble() ?? 0.0,
      commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      invoiceCount: (json['invoiceCount'] as num?)?.toInt() ?? 0,
      status: CommissionStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => CommissionStatus.pending,
      ),
      approvedBy: json['approvedBy'] as String?,
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'] as String)
          : null,
      paidBy: json['paidBy'] as String?,
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'employeeEmail': employeeEmail,
    'employeeName': employeeName,
    'periodMonth': periodMonth,
    'periodYear': periodYear,
    'totalSales': totalSales,
    'commissionRate': commissionRate,
    'commissionAmount': commissionAmount,
    'invoiceCount': invoiceCount,
    'status': status.name,
    'approvedBy': approvedBy,
    'approvedAt': approvedAt?.toIso8601String(),
    'paidBy': paidBy,
    'paidAt': paidAt?.toIso8601String(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  CommissionModel copyWith({
    CommissionStatus? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? paidBy,
    DateTime? paidAt,
    String? notes,
    DateTime? updatedAt,
  }) {
    return CommissionModel(
      id: id,
      employeeId: employeeId,
      employeeEmail: employeeEmail,
      employeeName: employeeName,
      periodMonth: periodMonth,
      periodYear: periodYear,
      totalSales: totalSales,
      commissionRate: commissionRate,
      commissionAmount: commissionAmount,
      invoiceCount: invoiceCount,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      paidBy: paidBy ?? this.paidBy,
      paidAt: paidAt ?? this.paidAt,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension CommissionStatusExtension on CommissionStatus {
  String get label {
    switch (this) {
      case CommissionStatus.pending:
        return 'Pending Approval';
      case CommissionStatus.approved:
        return 'Approved';
      case CommissionStatus.paid:
        return 'Paid';
      case CommissionStatus.rejected:
        return 'Rejected';
    }
  }
}

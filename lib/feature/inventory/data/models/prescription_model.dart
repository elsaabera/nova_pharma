/// Status of a prescription
enum PrescriptionStatus { pending, approved, rejected, expired }

/// Prescription model for pharmacy regulatory compliance
class PrescriptionModel {
  final String id;
  final String customerId;
  final String? customerName;
  final String? customerEmail;
  final String prescribedBy; // Doctor name
  final String? doctorLicense; // Doctor license number
  final String? documentUrl; // Image/PDF URL
  final DateTime prescriptionDate;
  final DateTime? expiryDate; // Prescription validity
  final PrescriptionStatus status;
  final String? approvedBy; // Pharmacist UID
  final String? approvedByName;
  final DateTime? approvalDate;
  final String? rejectionReason;
  final List<String> productBarcodes; // Prescribed products
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PrescriptionModel({
    required this.id,
    required this.customerId,
    this.customerName,
    this.customerEmail,
    required this.prescribedBy,
    this.doctorLicense,
    this.documentUrl,
    required this.prescriptionDate,
    this.expiryDate,
    this.status = PrescriptionStatus.pending,
    this.approvedBy,
    this.approvedByName,
    this.approvalDate,
    this.rejectionReason,
    this.productBarcodes = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if prescription is still valid
  bool get isValid {
    if (status != PrescriptionStatus.approved) return false;
    if (expiryDate == null) return true;
    return expiryDate!.isAfter(DateTime.now());
  }

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionModel(
      id: json['id'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      customerName: json['customerName'] as String?,
      customerEmail: json['customerEmail'] as String?,
      prescribedBy: json['prescribedBy'] as String? ?? '',
      doctorLicense: json['doctorLicense'] as String?,
      documentUrl: json['documentUrl'] as String?,
      prescriptionDate: json['prescriptionDate'] is String
          ? DateTime.parse(json['prescriptionDate'])
          : (json['prescriptionDate'] as DateTime),
      expiryDate: json['expiryDate'] != null
          ? (json['expiryDate'] is String
                ? DateTime.parse(json['expiryDate'])
                : json['expiryDate'] as DateTime)
          : null,
      status: PrescriptionStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => PrescriptionStatus.pending,
      ),
      approvedBy: json['approvedBy'] as String?,
      approvedByName: json['approvedByName'] as String?,
      approvalDate: json['approvalDate'] != null
          ? (json['approvalDate'] is String
                ? DateTime.parse(json['approvalDate'])
                : json['approvalDate'] as DateTime)
          : null,
      rejectionReason: json['rejectionReason'] as String?,
      productBarcodes:
          (json['productBarcodes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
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
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'prescribedBy': prescribedBy,
      'doctorLicense': doctorLicense,
      'documentUrl': documentUrl,
      'prescriptionDate': prescriptionDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'status': status.name,
      'approvedBy': approvedBy,
      'approvedByName': approvedByName,
      'approvalDate': approvalDate?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'productBarcodes': productBarcodes,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  PrescriptionModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerEmail,
    String? prescribedBy,
    String? doctorLicense,
    String? documentUrl,
    DateTime? prescriptionDate,
    DateTime? expiryDate,
    PrescriptionStatus? status,
    String? approvedBy,
    String? approvedByName,
    DateTime? approvalDate,
    String? rejectionReason,
    List<String>? productBarcodes,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PrescriptionModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      prescribedBy: prescribedBy ?? this.prescribedBy,
      doctorLicense: doctorLicense ?? this.doctorLicense,
      documentUrl: documentUrl ?? this.documentUrl,
      prescriptionDate: prescriptionDate ?? this.prescriptionDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedByName: approvedByName ?? this.approvedByName,
      approvalDate: approvalDate ?? this.approvalDate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      productBarcodes: productBarcodes ?? this.productBarcodes,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

extension PrescriptionStatusExtension on PrescriptionStatus {
  String get label {
    switch (this) {
      case PrescriptionStatus.pending:
        return 'Pending Review';
      case PrescriptionStatus.approved:
        return 'Approved';
      case PrescriptionStatus.rejected:
        return 'Rejected';
      case PrescriptionStatus.expired:
        return 'Expired';
    }
  }
}

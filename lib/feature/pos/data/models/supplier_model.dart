import 'package:equatable/equatable.dart';

/// Supplier/Vendor model for tracking product sources
class SupplierModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? taxId;
  final String? licenseNumber;
  final bool isActive;
  final DateTime createdAt;
  final String? notes;

  const SupplierModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.taxId,
    this.licenseNumber,
    this.isActive = true,
    required this.createdAt,
    this.notes,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      taxId: json['taxId'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] is String
          ? DateTime.parse(json['createdAt'])
          : (json['createdAt'] as DateTime),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'taxId': taxId,
      'licenseNumber': licenseNumber,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  SupplierModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? taxId,
    String? licenseNumber,
    bool? isActive,
    DateTime? createdAt,
    String? notes,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      taxId: taxId ?? this.taxId,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    address,
    taxId,
    licenseNumber,
    isActive,
    createdAt,
    notes,
  ];
}

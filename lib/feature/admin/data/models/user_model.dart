/// Enhanced User Model with employee management features
/// Backward compatible with existing user data
class UserModel {
  // Core fields (existing)
  final String uid;
  final String email;
  final String role; // 'admin', 'user', 'customer'
  final DateTime createdAt;
  final bool isActive;
  final String? displayName;

  // Enterprise fields (new)
  final String? phone;
  final String? address;
  final String? profilePhotoUrl;
  final String? branchId; // Assigned branch for employee
  final EmployeeData? employeeData; // Employee-specific information
  final List<String>? permissions; // Granular permissions
  final DateTime? lastLogin;
  final Map<String, dynamic>? metadata;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.createdAt,
    this.isActive = true,
    this.displayName,
    // Enterprise fields with defaults
    this.phone,
    this.address,
    this.profilePhotoUrl,
    this.branchId,
    this.employeeData,
    this.permissions,
    this.lastLogin,
    this.metadata,
  });

  /// Check if user is admin
  bool get isAdmin => role.toLowerCase() == 'admin';

  /// Check if user is employee
  bool get isEmployee => role.toLowerCase() == 'user';

  /// Check if user is customer
  bool get isCustomer => role.toLowerCase() == 'customer';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      // Existing fields (backward compatible)
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
      displayName: json['displayName'],
      // Enterprise fields (safe with null defaults)
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      profilePhotoUrl: json['profilePhotoUrl'] as String?,
      branchId: json['branchId'] as String?,
      employeeData: json['employeeData'] != null
          ? EmployeeData.fromJson(json['employeeData'] as Map<String, dynamic>)
          : null,
      permissions: json['permissions'] != null
          ? List<String>.from(json['permissions'] as List)
          : null,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // Existing fields
      'uid': uid,
      'email': email,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'displayName': displayName,
      // Enterprise fields
      'phone': phone,
      'address': address,
      'profilePhotoUrl': profilePhotoUrl,
      'branchId': branchId,
      'employeeData': employeeData?.toJson(),
      'permissions': permissions,
      'lastLogin': lastLogin?.toIso8601String(),
      'metadata': metadata,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? role,
    DateTime? createdAt,
    bool? isActive,
    String? displayName,
    String? phone,
    String? address,
    String? profilePhotoUrl,
    String? branchId,
    EmployeeData? employeeData,
    List<String>? permissions,
    DateTime? lastLogin,
    Map<String, dynamic>? metadata,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      branchId: branchId ?? this.branchId,
      employeeData: employeeData ?? this.employeeData,
      permissions: permissions ?? this.permissions,
      lastLogin: lastLogin ?? this.lastLogin,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Employee-specific data nested in UserModel
class EmployeeData {
  final String employeeId;
  final String position; // cashier, pharmacist, manager
  final DateTime hireDate;
  final double? salary;
  final double? commissionRate; // Percentage of sales
  final String? emergencyContact;
  final String? emergencyPhone;
  final String? licenseNumber; // For pharmacists
  final DateTime? licenseExpiry;
  final List<String>? qualifications;
  final String? notes;

  const EmployeeData({
    required this.employeeId,
    required this.position,
    required this.hireDate,
    this.salary,
    this.commissionRate,
    this.emergencyContact,
    this.emergencyPhone,
    this.licenseNumber,
    this.licenseExpiry,
    this.qualifications,
    this.notes,
  });

  factory EmployeeData.fromJson(Map<String, dynamic> json) {
    return EmployeeData(
      employeeId: json['employeeId'] as String,
      position: json['position'] as String,
      hireDate: DateTime.parse(json['hireDate']),
      salary: json['salary'] != null
          ? (json['salary'] as num).toDouble()
          : null,
      commissionRate: json['commissionRate'] != null
          ? (json['commissionRate'] as num).toDouble()
          : null,
      emergencyContact: json['emergencyContact'] as String?,
      emergencyPhone: json['emergencyPhone'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      licenseExpiry: json['licenseExpiry'] != null
          ? DateTime.parse(json['licenseExpiry'])
          : null,
      qualifications: json['qualifications'] != null
          ? List<String>.from(json['qualifications'] as List)
          : null,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'position': position,
      'hireDate': hireDate.toIso8601String(),
      'salary': salary,
      'commissionRate': commissionRate,
      'emergencyContact': emergencyContact,
      'emergencyPhone': emergencyPhone,
      'licenseNumber': licenseNumber,
      'licenseExpiry': licenseExpiry?.toIso8601String(),
      'qualifications': qualifications,
      'notes': notes,
    };
  }

  EmployeeData copyWith({
    String? employeeId,
    String? position,
    DateTime? hireDate,
    double? salary,
    double? commissionRate,
    String? emergencyContact,
    String? emergencyPhone,
    String? licenseNumber,
    DateTime? licenseExpiry,
    List<String>? qualifications,
    String? notes,
  }) {
    return EmployeeData(
      employeeId: employeeId ?? this.employeeId,
      position: position ?? this.position,
      hireDate: hireDate ?? this.hireDate,
      salary: salary ?? this.salary,
      commissionRate: commissionRate ?? this.commissionRate,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      qualifications: qualifications ?? this.qualifications,
      notes: notes ?? this.notes,
    );
  }
}

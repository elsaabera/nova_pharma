/// Branch model for multi-branch pharmacy support
class BranchModel {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final String? email;
  final String managerId;
  final String? managerName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  BranchModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.email,
    required this.managerId,
    this.managerName,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      managerId: json['managerId'] as String? ?? '',
      managerName: json['managerName'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] is String
          ? DateTime.parse(json['createdAt'])
          : (json['createdAt'] as DateTime),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] is String
              ? DateTime.parse(json['updatedAt'])
              : json['updatedAt'] as DateTime)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'managerId': managerId,
      'managerName': managerName,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  BranchModel copyWith({
    String? id,
    String? name,
    String? address,
    String? phone,
    String? email,
    String? managerId,
    String? managerName,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BranchModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
